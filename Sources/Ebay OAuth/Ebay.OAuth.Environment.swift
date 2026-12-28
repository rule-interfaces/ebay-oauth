public import Ebay
public import IETF_RFC_3986

extension Ebay.OAuth {
    // UNFROZEN: a list of environments that may grow
    public enum Environment: Hashable, Sendable, CaseIterable {
        case production
        case sandbox
    }
}

extension Ebay.OAuth.Environment {
    public var service: IETF.RFC.`3986`.URI {
        switch self {
        case .production: IETF.RFC.`3986`.URI(unchecked: "https://api.ebay.com/identity/v1/oauth2/token")
        case .sandbox: IETF.RFC.`3986`.URI(unchecked: "https://api.sandbox.ebay.com/identity/v1/oauth2/token")
        }
    }

    public var page: IETF.RFC.`3986`.URI {
        switch self {
        case .production: IETF.RFC.`3986`.URI(unchecked: "https://auth.ebay.com/oauth2/authorize")
        case .sandbox: IETF.RFC.`3986`.URI(unchecked: "https://auth.sandbox.ebay.com/oauth2/authorize")
        }
    }
}
