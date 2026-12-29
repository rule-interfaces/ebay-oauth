#if Signature
    import Byte
    import Clock_Concurrency
    import Ebay_OAuth
    import Ebay_OAuth_Signature
    import HTTP
    import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_8032
    import IETF_RFC_9110
    import IETF_RFC_9421
    import IETF_RFC_9651
    import Testing
    import Time

    @Suite struct `Ebay.OAuth.Signer Tests` {
        typealias Request = IETF.RFC.`9110`.Message.Request<[Byte]>

        static let now = Time.Instant(secondsSinceUnixEpoch: 1_658_440_308)
        static let input = #"sig1=("content-digest" "x-ebay-signature-key" "@method" "@path" "@authority");created=1658440308"#
        static let empty = #"sig1=("x-ebay-signature-key" "@method" "@path" "@authority");created=1658440308"#

        static func request(
            _ method: IETF.RFC.`9110`.Method = .post,
            _ address: String = "http://localhost:8080/verifysignature",
            content: [Byte]?
        ) throws -> Request {
            Request(method: method, target: .resource(try IETF.RFC.`3986`.URI(address)), content: content)
        }

        static func value(_ name: String, of request: Request) -> [String] { request.headers[.init(unchecked: name)].map(\.text) }

        @Test(arguments: [Example.edwards, .rsa])
        func `eBay's own example with a body gets the four headers eBay prints`(_ example: Example) throws {
            var request = try Self.request(content: Example.body)
            try request.sign(by: example.signer(example), at: Self.now)
            #expect(request.headers.map(\.name.description) == ["Content-Digest", "x-ebay-signature-key", "Signature-Input", "Signature"])
            #expect(Self.value("content-digest", of: request) == ["sha-256=:X48E9qOokqqrvdts8nOJRJN3OWDUoyWxBf7kbu9DBPE=:"])
            #expect(Self.value("x-ebay-signature-key", of: request) == [example.key])
            #expect(Self.value("signature-input", of: request) == [Self.input])
            #expect(Self.value("signature", of: request) == [example.signature])
        }

        @Test(arguments: [nil, []] as [[Byte]?])
        func `a request without a body has no digest and does not name one`(_ content: [Byte]?) throws {
            var request = try Self.request(.get, "https://apiz.ebay.com/sell/finances/v1/payout?limit=2", content: content)
            try request.sign(by: Example.edwards.signer(.edwards), at: Self.now)
            #expect(Self.value("content-digest", of: request).isEmpty)
            #expect(Self.value("signature-input", of: request) == [Self.empty])
            let signature = try #require(try IETF.RFC.`9421`.Signatures(request.headers)[.init("sig1")])
            let verifier = IETF.RFC.`9421`.Verifier(try Example.edwards.edwards().publicKey)
            try signature.verify(.init(request), by: verifier, at: Self.now, requiring: .init())
            request.method = .post
            #expect(throws: IETF.RFC.`9421`.Error.invalid) {
                try signature.verify(.init(request), by: verifier, at: Self.now, requiring: .init())
            }
        }

        @Test func `a request signed again carries one signature, of its new body`() throws {
            var request = try Self.request(content: [])
            request.headers.append(.init(name: .authorization, value: .init(unchecked: "Bearer a")))
            try request.sign(by: Example.rsa.signer(.rsa), at: Self.now)
            request.content = Example.body
            try request.sign(by: Example.edwards.signer(.edwards), at: Self.now)
            #expect(Self.value("signature", of: request) == [Example.edwards.signature])
            #expect(request.headers.count == 5)
        }

        @Test func `a target without a host is not signed`() throws {
            var request = Request(method: .get, target: try .init("/sell/finances/v1/payout"))
            #expect(throws: Ebay.OAuth.Signer.Error.signature(.component(.path, .absent))) {
                try request.sign(by: Example.edwards.signer(.edwards), at: Self.now)
            }
        }

        @Test func `a client signs what goes through it, and refuses what it cannot sign`() async throws {
            let network = HTTP.Client.answered { request in
                let text = request.headers.map(\.value.text).joined(separator: "\n")
                return IETF.RFC.`9110`.Message.Response(status: .ok, content: text.utf8.map(Byte.init(bitPattern:)))
            }
            let client = network.signed(by: try Example.edwards.signer(.edwards), wall: Clock.Wall(fixed: Self.now))
            let response = try await client.send(Self.request(content: Example.body))
            let text = String(decoding: (response.content ?? []).map(\.bitPattern), as: UTF8.self)
            #expect(text.hasSuffix(Self.input + "\n" + Example.edwards.signature))
            await #expect(throws: HTTP.Client.Error.malformed) {
                try await client.send(Request(method: .get, target: .init("/sell/finances/v1/payout")))
            }
        }

        @Test func `a client signs only the requests it is told to sign`() async throws {
            let network = HTTP.Client.answered { request in
                IETF.RFC.`9110`.Message.Response(status: request.headers[.init(unchecked: "Signature")].isEmpty ? .noContent : .ok)
            }
            let signer = try Example.edwards.signer(.edwards)
            let client = network.signed(by: signer, wall: Clock.Wall(fixed: Self.now)) { $0.method == .post }
            #expect(try await client.send(Self.request(content: Example.body)).status == .ok)
            #expect(try await client.send(Self.request(.get, content: nil)).status == .noContent)
        }

        @Test(arguments: [Example.edwards, .rsa])
        func `no private key is in what is printed, reflected or dumped`(_ example: Example) throws {
            let signer = try example.signer(example)
            var dumped = ""
            dump(signer, to: &dumped)
            #expect("\(signer)" == "hidden")
            #expect(String(reflecting: signer) == "hidden")
            #expect(Mirror(reflecting: signer).children.isEmpty)
            #expect(!dumped.contains("PrivateKey"))
        }
    }
#endif
