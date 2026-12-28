public import Ebay
public import IETF_RFC_9110
public import OAuth

extension Ebay.OAuth {
    // UNFROZEN: a list of families that may grow
    public enum Family: Hashable, Sendable, CaseIterable {
        case rest
        case trading
        case order
        case policy
    }
}

extension Ebay.OAuth.Family {
    public func field(for token: OAuth::OAuth.Token) throws(IETF.RFC.`9110`.Field.Error) -> IETF.RFC.`9110`.Field {
        let access = token.access.value
        return switch self {
        case .rest: IETF.RFC.`9110`.Field(name: .authorization, value: try .init(access.authorizationHeaderValue()))
        case .trading: IETF.RFC.`9110`.Field(name: .init(unchecked: "X-EBAY-API-IAF-TOKEN"), value: try .init(access.token))
        case .order: IETF.RFC.`9110`.Field(name: .authorization, value: try .init("IAF " + access.token))
        case .policy: IETF.RFC.`9110`.Field(name: .init(unchecked: "X-EBAY-SOA-SECURITY-IAFTOKEN"), value: try .init(access.token))
        }
    }
}
