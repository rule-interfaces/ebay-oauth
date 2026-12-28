#if Signature
    public import Ebay_OAuth
    public import IETF_RFC_9421
    public import IETF_RFC_9530

    extension Ebay.OAuth.Signer {
        // UNFROZEN: a list of failure kinds that may grow
        public enum Error: Swift.Error, Hashable {
            case digest(IETF.RFC.`9530`.Error)
            case signature(IETF.RFC.`9421`.Error)
        }
    }
#endif
