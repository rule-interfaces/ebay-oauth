public import Ebay

extension Ebay.OAuth {
    // UNFROZEN: a list of wishes that may grow
    public enum Prompt: String, Hashable, Sendable {
        case login
    }
}
