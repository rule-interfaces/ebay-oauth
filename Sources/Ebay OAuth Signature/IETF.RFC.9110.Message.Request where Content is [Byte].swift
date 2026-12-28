#if Signature
    public import Byte
    public import Ebay_OAuth
    public import IETF_RFC_9110
    import IETF_RFC_9421
    import IETF_RFC_9530
    import IETF_RFC_9651
    public import Time

    extension IETF.RFC.`9110`.Message.Request where Content == [Byte] {
        public mutating func sign(by signer: Ebay.OAuth.Signer, at now: Time.Instant) throws(Ebay.OAuth.Signer.Error) {
            for name in [.contentDigest, .signatureKey, .signatureInput, .signature] as [IETF.RFC.`9110`.Field.Name] { headers.remove(name) }
            var covered: [IETF.RFC.`9421`.Component] = [.field(.signatureKey), .method, .path, .authority]
            if let content, !content.isEmpty {
                headers.append(IETF.RFC.`9110`.Field(name: .contentDigest, value: try Self.digest(content)))
                covered.insert(.field(.contentDigest), at: 0)
            }
            headers.append(IETF.RFC.`9110`.Field(name: .signatureKey, value: signer.key))
            do throws(IETF.RFC.`9421`.Error) {
                try sign(.init(covered, created: now), label: IETF.RFC.`9651`.Key(unchecked: "sig1"), by: signer.signer())
            } catch {
                throw .signature(error)
            }
        }

        private static func digest(_ content: [Byte]) throws(Ebay.OAuth.Signer.Error) -> IETF.RFC.`9110`.Field.Value {
            do throws(IETF.RFC.`9530`.Error) {
                guard let value = try IETF.RFC.`9530`.Integrity(of: content).value else { throw .missing }
                return value
            } catch {
                throw .digest(error)
            }
        }
    }
#endif
