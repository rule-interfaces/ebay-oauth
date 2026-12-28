public import Ebay
public import IETF_RFC_6749

extension Ebay.OAuth {
    public struct Redirect: Hashable, Sendable {
        public let name: String

        public init(_ name: String) throws(IETF.RFC.`6749`.Error) {
            guard !name.isEmpty, name.utf8.allSatisfy({ 0x21...0x7E ~= $0 }) else {
                throw .invalidParameter("redirect_uri", reason: "must be the name eBay registered, in visible characters")
            }
            self.name = name
        }
    }
}
