#if Signature
    public import Byte
    public import Clock_Concurrency
    public import Ebay_OAuth
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_9110
    import Time

    extension HTTP.Client {
        public func signed(
            by signer: Ebay.OAuth.Signer,
            wall: Clock.Wall,
            where isAsked: @escaping @Sendable (IETF.RFC.`9110`.Message.Request<[Byte]>) -> Bool = { _ in true }
        ) -> Self {
            prepared(knowing: { request, presence throws(HTTP.Client.Error) in
                guard isAsked(request) else { return request }
                if case .streamed = presence, request.content == nil { throw .streamedBody }
                var signed = request
                do throws(Ebay.OAuth.Signer.Error) {
                    try signed.sign(by: signer, at: wall.now)
                } catch {
                    throw .malformed
                }
                return signed
            })
        }
    }
#endif
