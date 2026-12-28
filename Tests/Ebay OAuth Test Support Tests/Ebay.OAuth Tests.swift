import Ebay_OAuth
import Ebay_OAuth_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Ebay.OAuth Tests` {
    static let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 0))

    @Test func `a calling package gets the token it invented, without a network`() async throws {
        let answer = try IETF.RFC.`6749`.Token.Response(accessToken: .init("access-invented"), tokenType: .bearer, expiresIn: .seconds(7200))
        let login = try Ebay.OAuth.invented(granting: answer, wall: Self.wall)
        let grant = Ebay.OAuth.Grant.client(try .init("https://api.ebay.com/oauth/api_scope"))
        #expect(try await login.token(by: grant).access.value.token == "access-invented")
        #expect(login.environment == .sandbox)
    }

    @Test func `a calling package gets the refusal it invented`() async throws {
        let refusal = try IETF.RFC.`6749`.Token.Error(code: .invalidClient)
        let login = try Ebay.OAuth.invented(in: .production, refusing: refusal, wall: Self.wall)
        await #expect(throws: OAuth.Error.refused(refusal)) {
            try await login.credential(refreshing: OAuth.Hidden(.init("refresh-invented"))).token()
        }
        #expect(login.environment == .production)
    }
}
