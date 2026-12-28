#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Ebay_OAuth
    import Ebay_OAuth_Test_Support
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        struct Fixed: RandomNumberGenerator {
            func next() -> UInt64 { 0x0123_4567_89AB_CDEF }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A login, its consent, its credentials and its tokens`() async throws {
            let wall = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 1_798_000_000))
            let answer = try IETF.RFC.`6749`.Token.Response(accessToken: .init("access-invented"), tokenType: .bearer, expiresIn: .seconds(7_200))
            let login = try Ebay.OAuth.invented(granting: answer, wall: wall)
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }
            let identifier = try IETF.RFC.`6749`.Client.Identifier("client-invented")
            let secret = OAuth.Hidden(try IETF.RFC.`6749`.Client.Secret("secret-invented"))
            let refresh = OAuth.Hidden(try IETF.RFC.`6749`.Token.Refresh("refresh-invented"))
            let scope = try IETF.RFC.`6749`.Scope("https://api.ebay.com/oauth/api_scope")
            let redirect = try Ebay.OAuth.Redirect("Some_Company-SomeComp-App-PRD-abcdef")
            let store = OAuth.Store.Memory()
            var generator = Fixed()
            let consent = try login.consent(to: scope, redirect: redirect, using: &generator)
            let back = try IETF.RFC.`3986`.URI("https://app.example.com/back?code=c&state=" + consent.state.value.description)
            let token = try await login.token(by: .refresh(refresh))
            let credential = login.credential(in: store)

            Self.record("Ebay.OAuth.Environment.service", expected: 3) { Benchmark.consume(Ebay.OAuth.Environment.sandbox.service) }
            Self.record("Ebay.OAuth.Environment.page", expected: 3) { Benchmark.consume(Ebay.OAuth.Environment.sandbox.page) }
            Self.record("Ebay.OAuth.Redirect.init(_:)", expected: 0) {
                do throws(IETF.RFC.`6749`.Error) { Benchmark.consume(try Ebay.OAuth.Redirect("Some_Company-SomeComp-App-PRD-abcdef")) } catch {}
            }
            Self.record("Ebay.OAuth.init(in:as:secret:over:wall:)", expected: 6) {
                Benchmark.consume(Ebay.OAuth(in: .sandbox, as: identifier, secret: secret, over: network, wall: wall))
            }
            Self.record("Ebay.OAuth.credential(refreshing:in:)", expected: 2) { Benchmark.consume(login.credential(refreshing: refresh, in: store)) }
            Self.record("Ebay.OAuth.credential(for:in:)", expected: 2) { Benchmark.consume(login.credential(for: scope, in: store)) }
            Self.record("Ebay.OAuth.credential(in:)", expected: 2) { Benchmark.consume(login.credential(in: store)) }
            // CEILING: The state, the query and the address are each made for this one consent.
            Self.record("Ebay.OAuth.consent(to:redirect:prompt:using:)", expected: 16) {
                var generator = Fixed()
                do throws(OAuth.Error) { Benchmark.consume(try login.consent(to: scope, redirect: redirect, using: &generator)) } catch {}
            }
            Self.record("Ebay.OAuth.Family.field(for:)", expected: 1) {
                do throws(IETF.RFC.`9110`.Field.Error) { Benchmark.consume(try Ebay.OAuth.Family.order.field(for: token)) } catch {}
            }
            Self.record("HTTP.Client.authorized(by:for:)", expected: 4) { Benchmark.consume(network.authorized(by: credential, for: .trading)) }
            // CEILING: The request body, its headers and the answer read from JSON are each made for this one request.
            await Self.record("Ebay.OAuth.token(by:)", expected: 24) {
                do throws(OAuth.Error) { Benchmark.consume(try await login.token(by: .refresh(refresh))) } catch {}
            }
            await Self.record("Ebay.OAuth.token(for:answer:)", expected: 27) {
                do throws(OAuth.Error) { Benchmark.consume(try await login.token(for: consent, answer: back)) } catch {}
            }
        }
    }
#endif
