#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Ebay_OAuth
    import Ebay_OAuth_Signature
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `A signer, a signed request and a client that signs`() throws {
            let secret = try IETF.RFC.`8032`.Ed25519.PrivateKey(rawRepresentation: Array(repeating: 7, count: 32))
            let modulus = try #require(IETF.RFC.`8017`.PrivateKey(modulus: [0x0C, 0xA1], publicExponent: [17], privateExponent: [0x0A, 0xC1]))
            let key = IETF.RFC.`9110`.Field.Value(unchecked: "key-invented")
            let signer = Ebay.OAuth.Signer(secret, key: key)
            let now = Time.Instant(secondsSinceUnixEpoch: 1_798_000_000)
            let content = "{}".utf8.map(Byte.init(bitPattern:))
            let target = IETF.RFC.`9110`.Target.resource(try .init("https://api.ebay.com/a"))
            let request = IETF.RFC.`9110`.Message.Request<[Byte]>(method: .post, target: target, content: content)
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }

            Self.record("Ebay.OAuth.Signer.init(_: IETF.RFC.8032.Ed25519.PrivateKey, key: IETF.RFC.9110.Field.Value)", expected: 0) {
                Benchmark.consume(Ebay.OAuth.Signer(secret, key: key))
            }
            Self.record("Ebay.OAuth.Signer.init(_: IETF.RFC.8017.PrivateKey, key: IETF.RFC.9110.Field.Value)", expected: 0) {
                Benchmark.consume(Ebay.OAuth.Signer(modulus, key: key))
            }
            Self.record("Ebay.OAuth.Signer.description", expected: 0) { Benchmark.consume(signer.description) }
            Self.record("Ebay.OAuth.Signer.debugDescription", expected: 0) { Benchmark.consume(signer.debugDescription) }
            Self.record("Ebay.OAuth.Signer.customMirror", expected: 3) { Benchmark.consume(signer.customMirror) }
            Self.record("IETF.RFC.9110.Message.Request.sign(by:at:)", expected: 100) {
                var signed = request
                do throws(Ebay.OAuth.Signer.Error) { try signed.sign(by: signer, at: now) } catch {}
                Benchmark.consume(signed)
            }
            Self.record("HTTP.Client.signed(by:wall:)", expected: 3) { Benchmark.consume(network.signed(by: signer, wall: Clock.Wall(fixed: now))) }
        }
    }
#endif
