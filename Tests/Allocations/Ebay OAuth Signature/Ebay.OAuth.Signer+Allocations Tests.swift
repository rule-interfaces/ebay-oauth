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
            let modulus: [UInt8] = [
                0xF9, 0x32, 0x18, 0x6D, 0x3C, 0xF7, 0xF5, 0x41, 0x2F, 0xE6, 0xC1, 0xBB, 0x5F, 0x15, 0x1B, 0xFD,
                0x7E, 0xD4, 0xBE, 0x83, 0x60, 0x4A, 0xF6, 0xA8, 0x5D, 0x84, 0xEB, 0xCD, 0x54, 0x59, 0xEE, 0x54,
                0xE6, 0x77, 0x87, 0xBA, 0xD6, 0x27, 0xF9, 0xF8, 0x25, 0xFD, 0xB9, 0xC3, 0x43, 0x66, 0x49, 0xE3,
                0x21, 0x79, 0xAB, 0x1C, 0x24, 0x0F, 0x0E, 0xA1, 0xDE, 0x12, 0xE9, 0x21, 0xB9, 0x7D, 0xED, 0x87,
            ]
            let exponent: [UInt8] = [
                0xC8, 0x06, 0xFC, 0x30, 0x83, 0x66, 0x0E, 0x09, 0xDB, 0x67, 0x81, 0x4E, 0xE4, 0x0D, 0xCF, 0xBF,
                0xF5, 0x94, 0xD3, 0xB0, 0x25, 0x15, 0x47, 0x54, 0xF2, 0x6C, 0x85, 0xD2, 0xF5, 0xC8, 0x92, 0x53,
                0x22, 0x83, 0x0D, 0x50, 0xFE, 0x52, 0xDB, 0x83, 0x84, 0xF9, 0x04, 0xF3, 0xF7, 0x6C, 0xFF, 0x29,
                0x53, 0xE5, 0x82, 0x1F, 0xA8, 0x99, 0xCF, 0x87, 0x03, 0x4D, 0x17, 0x18, 0xF9, 0xA2, 0x0B, 0xB1,
            ]
            let rsa = try #require(IETF.RFC.`8017`.PrivateKey(modulus: modulus, publicExponent: [1, 0, 1], privateExponent: exponent))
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
                Benchmark.consume(Ebay.OAuth.Signer(rsa, key: key))
            }
            Self.record("Ebay.OAuth.Signer.description", expected: 0) { Benchmark.consume(signer.description) }
            Self.record("Ebay.OAuth.Signer.debugDescription", expected: 0) { Benchmark.consume(signer.debugDescription) }
            Self.record("Ebay.OAuth.Signer.customMirror", expected: 3) { Benchmark.consume(signer.customMirror) }
            // CEILING: The covered fields, the text that is signed and the four headers are each made for this one request.
            Self.record("IETF.RFC.9110.Message.Request.sign(by:at:)", expected: 92) {
                var signed = request
                do throws(Ebay.OAuth.Signer.Error) { try signed.sign(by: signer, at: now) } catch {}
                Benchmark.consume(signed)
            }
            // CEILING: The client it returns holds closures, each with the signer and the clock it captures.
            Self.record("HTTP.Client.signed(by:wall:where:)", expected: 7) { Benchmark.consume(network.signed(by: signer, wall: Clock.Wall(fixed: now))) }
        }
    }
#endif
