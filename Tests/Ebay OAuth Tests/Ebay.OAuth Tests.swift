import Byte
import Clock_Concurrency
import Ebay_OAuth
import HTTP
import HTTP_Client
import IETF_RFC_3986
import IETF_RFC_6749
import IETF_RFC_6750
import IETF_RFC_9110
import OAuth
import Random
import Standard_Library_Extensions_Test_Support
import Testing
import Time

@Suite(.hang) struct `Ebay.OAuth Tests` {
    static let scope = "https://api.ebay.com/oauth/api_scope https://api.ebay.com/oauth/api_scope/sell.finances"
    static let coded = "https%3A%2F%2Fapi.ebay.com%2Foauth%2Fapi_scope+https%3A%2F%2Fapi.ebay.com%2Foauth%2Fapi_scope%2Fsell.finances"

    static func refresh(_ text: String) throws -> OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh> { OAuth.Hidden(try .init(text)) }

    static func redirect() throws -> Ebay.OAuth.Redirect { try .init("Some_Company-SomeComp-App-PRD-abcdef") }

    static func attempt(_ login: Ebay.OAuth, prompt: Ebay.OAuth.Prompt? = nil, seed: UInt64 = 1) throws -> Ebay.OAuth.Consent {
        var generator = Random.Splitmix64(seed: seed)
        return try login.consent(to: .init(scope), redirect: redirect(), prompt: prompt, using: &generator)
    }

    static func back(_ consent: Ebay.OAuth.Consent, _ query: String) throws -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI("https://app.example.com/back?\(query)&state=\(consent.state.value.rawValue)")
    }

    @Test(arguments: [
        (Ebay.OAuth.Environment.production, "https://api.ebay.com/identity/v1/oauth2/token"),
        (.sandbox, "https://api.sandbox.ebay.com/identity/v1/oauth2/token"),
    ])
    func `an application token is one form with the client in the header`(_ environment: Ebay.OAuth.Environment, _ address: String) async throws {
        let service = Service { _ in
            Service.answer(#"{"access_token":"v^1.1#i^1#p^1#r^0","token_type":"Application Access Token","expires_in":7200,"refresh_token":"N/A"}"#)
        }
        let login = try service.login(in: environment)
        let token = try await login.token(by: .client(.init(Self.scope)))
        let request = try #require(await service.requests.first)
        #expect(await service.requests.count == 1)
        #expect(request.method == .post)
        #expect(request.target.reference == address)
        #expect(request.headers.map(\.name) == [.accept, .contentType, .authorization])
        #expect(
            request.headers.map(\.value.text) == [
                "application/json", "application/x-www-form-urlencoded", "Basic Y2xpZW50LWludmVudGVkOnNlY3JldCUyRmludmVudGVk",
            ]
        )
        #expect(await service.bodies == ["grant_type=client_credentials&scope=" + Self.coded])
        #expect(token.access.value.token == "v^1.1#i^1#p^1#r^0")
        #expect(token.refresh == nil)
        #expect(token.expires == token.issued + .seconds(7200))
        #expect(login.environment == environment)
    }

    @Test func `a refresh is sent without a scope, and its token keeps the refresh token`() async throws {
        let service = Service { _ in Service.granted("one") }
        let token = try await service.login().token(by: .refresh(Self.refresh("v^1.1#r")))
        #expect(await service.bodies == ["grant_type=refresh_token&refresh_token=v%5E1.1%23r"])
        #expect(token.refresh?.value.rawValue == "v^1.1#r")
    }

    @Test(arguments: [
        (Ebay.OAuth.Environment.production, "https://auth.ebay.com/oauth2/authorize?"),
        (.sandbox, "https://auth.sandbox.ebay.com/oauth2/authorize?"),
    ])
    func `the consent page gets the registered name, the scope and a fresh state`(_ environment: Ebay.OAuth.Environment, _ page: String) throws {
        let login = try Service { _ in Service.granted("one") }.login(in: environment)
        let consent = try Self.attempt(login)
        let query = "client_id=client-invented&redirect_uri=Some_Company-SomeComp-App-PRD-abcdef&response_type=code&scope=\(Self.coded)&state="
        #expect(consent.address.value == page + query + consent.state.value.rawValue)
        let again = try Self.attempt(login, prompt: .login, seed: 2)
        #expect(again.address.value.hasSuffix("&prompt=login"))
        #expect(again.state != consent.state)
    }

    @Test func `the answer of the consent page is exchanged for a token, with the registered name`() async throws {
        let clock = Clock.Test()
        let service = Service { count in
            count == 1
                ? Service.answer(
                    #"{"access_token":"one","expires_in":7200,"refresh_token":"r","refresh_token_expires_in":47304000,"token_type":"User Access Token"}"#
                )
                : Service.granted("two")
        }
        let login = try service.login(clock: clock)
        let consent = try Self.attempt(login)
        let token = try await login.token(for: consent, answer: Self.back(consent, "code=v%5E1.1%23i&expires_in=299"))
        #expect(await service.bodies == ["grant_type=authorization_code&code=v%5E1.1%23i&redirect_uri=Some_Company-SomeComp-App-PRD-abcdef"])
        #expect(token.renewable == token.issued + .seconds(47_304_000))
        let credential = login.credential(in: OAuth.Store.Memory(token))
        #expect(try await credential.token().access.value.token == "one")
        await clock.advance(by: .seconds(47_304_000))
        let error = await #expect(throws: OAuth.Error.ended) { try await credential.token() }
        #expect(error?.needsConsent == true)
        #expect(await service.requests.count == 1)
    }

    @Test func `an answer of another consent, a refusal by the user and an answer without a code get no token`() async throws {
        let service = Service { _ in Service.granted("one") }
        let login = try service.login()
        let (consent, other) = (try Self.attempt(login), try Self.attempt(login, seed: 2))
        await #expect(throws: OAuth.Error.state) { try await login.token(for: consent, answer: Self.back(other, "code=c")) }
        let denied = try IETF.RFC.`6749`.Authorization.Error(code: .accessDenied, state: consent.state.value)
        await #expect(throws: OAuth.Error.forbidden(denied)) {
            try await login.token(for: consent, answer: Self.back(consent, "error=access_denied"))
        }
        await #expect(throws: OAuth.Error.message(.missingParameter("code"))) {
            try await login.token(for: consent, answer: Self.back(consent, "a=b"))
        }
        #expect(await service.requests.isEmpty)
    }

    @Test(arguments: ["", "two words", "caf\u{E9}"])
    func `a name that eBay cannot have registered is refused`(_ name: String) {
        #expect(throws: IETF.RFC.`6749`.Error.self) { try Ebay.OAuth.Redirect(name) }
    }

    @Test func `a revoked refresh token needs a new consent, and is asked once`() async throws {
        let service = Service { _ in
            Service.answer(#"{"error_description":"invented words","error":"invalid_grant"}"#, status: .badRequest)
        }
        let credential = try service.login().credential(refreshing: Self.refresh("old"))
        let refusal = OAuth.Error.refused(try .init(code: .invalidGrant, description: "invented words"))
        await #expect(throws: refusal) { try await credential.token() }
        await #expect(throws: refusal) { try await credential.token() }
        #expect(refusal.needsConsent)
        #expect(await service.requests.count == 1)
    }

    @Test func `another refusal, and an answer that is none, need no new consent`() async throws {
        let refusal = Service { _ in Service.answer(#"{"error":"invalid_scope"}"#, status: .badRequest) }
        let refused = await #expect(throws: OAuth.Error.refused(try .init(code: .invalidScope))) {
            try await refusal.login().token(by: .client(.init("a")))
        }
        #expect(refused?.needsConsent == false)
        let broken = Service { _ in Service.answer("<html>", status: .serviceUnavailable) }
        await #expect(throws: OAuth.Error.status(.serviceUnavailable)) { try await broken.login().token(by: .client(.init("a"))) }
    }

    @Test func `twenty calls that wait for the first token share one request`() async throws {
        let service = Service { count in Service.granted("t\(count)") }
        let credential = try service.login().credential(for: .init(Self.scope))
        let tokens = try await withThrowingTaskGroup(of: String.self) { group in
            for _ in 0..<20 { group.addTask { try await credential.token().access.value.token } }
            return try await group.reduce(into: Set<String>()) { $0.insert($1) }
        }
        #expect(tokens == ["t1"])
        #expect(await service.requests.count == 1)
    }

    @Test func `a kept token is asked again a minute before its two hours end`() async throws {
        let clock = Clock.Test()
        let service = Service { count in Service.granted("t\(count)") }
        let credential = try service.login(clock: clock).credential(for: .init(Self.scope))
        #expect(try await credential.token().access.value.token == "t1")
        await clock.advance(by: .seconds(7139))
        #expect(try await credential.token().access.value.token == "t1")
        await clock.advance(by: .seconds(1))
        #expect(try await credential.token().access.value.token == "t2")
    }

    @Test(arguments: [
        (Ebay.OAuth.Family.rest, "Authorization", "Bearer t1"),
        (.trading, "X-EBAY-API-IAF-TOKEN", "t1"),
        (.order, "Authorization", "IAF t1"),
        (.policy, "X-EBAY-SOA-SECURITY-IAFTOKEN", "t1"),
    ])
    func `each family of APIs gets the token in its own header`(_ family: Ebay.OAuth.Family, _ name: String, _ value: String) async throws {
        let credential = try Service { count in Service.granted("t\(count)") }.login().credential(for: .init("a"))
        let api = Service { _ in Service.answer("") }
        let request = Service.Request(method: .get, target: .resource(try .init("https://api.ebay.com/a")))
        _ = try await api.client.authorized(by: credential, for: family).send(request)
        let sent = try #require(await api.requests.first)
        #expect(sent.headers.map(\.name.description) == [name])
        #expect(sent.headers.map(\.value.text) == [value])
        #expect(try await family.field(for: credential.token()).value.text == value)
    }

    @Test func `no secret is in what is printed, reflected or dumped`() throws {
        let login = try Service { _ in Service.granted("one") }.login()
        let grants: [Ebay.OAuth.Grant] = [
            .refresh(try Self.refresh("secret/invented")),
            .code(OAuth.Hidden(try .init("secret/invented")), redirect: try Self.redirect()),
        ]
        var dumped = ""
        dump(login, to: &dumped)
        dump(grants, to: &dumped)
        #expect(!(dumped + "\(login) \(grants)" + String(reflecting: login) + String(reflecting: grants)).contains("secret/invented"))
    }
}
