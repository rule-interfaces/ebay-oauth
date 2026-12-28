#if Signature
    public import Ebay_OAuth
    public import IETF_RFC_8017
    public import IETF_RFC_8032
    public import IETF_RFC_9110
    import IETF_RFC_9421

    extension Ebay.OAuth {
        public struct Signer: Sendable {
            let secret: Secret
            public let key: IETF.RFC.`9110`.Field.Value

            public init(_ secret: IETF.RFC.`8032`.Ed25519.PrivateKey, key: IETF.RFC.`9110`.Field.Value) {
                self.secret = .edwards(secret)
                self.key = key
            }

            public init(_ secret: IETF.RFC.`8017`.PrivateKey, key: IETF.RFC.`9110`.Field.Value) {
                self.secret = .rsa(secret)
                self.key = key
            }
        }
    }

    extension Ebay.OAuth.Signer {

        func signer() throws(IETF.RFC.`9421`.Error) -> IETF.RFC.`9421`.Signer {
            switch secret {
            case .edwards(let secret): IETF.RFC.`9421`.Signer(secret)
            case .rsa(let secret): try IETF.RFC.`9421`.Signer(.rsaPKCS1SHA256, key: secret)
            }
        }
    }

    extension Ebay.OAuth.Signer: CustomStringConvertible {
        public var description: String { "hidden" }
    }

    extension Ebay.OAuth.Signer: CustomDebugStringConvertible {
        public var debugDescription: String { description }
    }

    extension Ebay.OAuth.Signer: CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: []) }
    }
#endif
