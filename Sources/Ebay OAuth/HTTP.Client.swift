public import Ebay
public import HTTP
public import HTTP_Client
import IETF_RFC_9110
public import OAuth

extension HTTP.Client {
    public func authorized<Store>(by credential: OAuth.Credential<Store>, for family: Ebay.OAuth.Family) -> Self {
        authorized(by: credential) { token throws(IETF.RFC.`9110`.Field.Error) in try family.field(for: token) }
    }
}
