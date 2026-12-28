public import Ebay
public import IETF_RFC_6749
public import OAuth

extension Ebay.OAuth {
    // UNFROZEN: a list of grants that may grow
    public enum Grant: Hashable, Sendable {
        case client(IETF.RFC.`6749`.Scope)
        case code(OAuth::OAuth.Hidden<IETF.RFC.`6749`.Authorization.Code>, redirect: Redirect)
        case refresh(OAuth::OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh>)
    }
}
