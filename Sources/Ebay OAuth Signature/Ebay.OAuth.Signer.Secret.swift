#if Signature
    import Ebay_OAuth
    import IETF_RFC_8017
    import IETF_RFC_8032
    import IETF_RFC_9110
    import IETF_RFC_9421

    extension Ebay.OAuth.Signer {
        enum Secret: Sendable {
            case edwards(IETF.RFC.`8032`.Ed25519.PrivateKey)
            case rsa(IETF.RFC.`8017`.PrivateKey)
        }
    }
#endif
