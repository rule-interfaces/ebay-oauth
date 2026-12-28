public import Ebay
public import IETF_RFC_3986
public import IETF_RFC_6749
public import OAuth
import Secret
import WHATWG_URL_Form_Encoding

extension Ebay.OAuth {
    // UNFROZEN: a consent may gain parts
    public struct Consent: Hashable, Sendable {
        public let address: IETF.RFC.`3986`.URI
        public let redirect: Redirect
        public let state: OAuth::OAuth.Hidden<IETF.RFC.`6749`.State>
    }
}

extension Ebay.OAuth {
    public func consent(
        to scope: IETF.RFC.`6749`.Scope,
        redirect: Redirect,
        prompt: Prompt? = nil,
        using generator: inout some RandomNumberGenerator
    ) throws(OAuth::OAuth.Error) -> Consent {
        let state: IETF.RFC.`6749`.State
        do throws(IETF.RFC.`6749`.Error) {
            state = try IETF.RFC.`6749`.State(Secret(using: &generator).encoded)
        } catch {
            throw .message(error)
        }
        var pairs = [
            ("client_id", client.identifier.description),
            ("redirect_uri", redirect.name),
            ("response_type", "code"),
            ("scope", scope.description),
            ("state", state.description),
        ]
        if let prompt { pairs.append(("prompt", prompt.rawValue)) }
        return Consent(
            address: IETF.RFC.`3986`.URI(unchecked: environment.page.value + "?" + WHATWG.Form_URL_Encoded.serialize(pairs)),
            redirect: redirect,
            state: OAuth::OAuth.Hidden(state)
        )
    }

    public func token(for consent: Consent, answer: IETF.RFC.`3986`.URI) async throws(OAuth::OAuth.Error) -> OAuth::OAuth.Token {
        let answer = try Self.redirect(answer)
        guard answer.state == consent.state.value else { throw .state }
        switch answer {
        case .error(let error): throw .forbidden(error)
        case .response(let response): return try await token(by: .code(OAuth::OAuth.Hidden(response.code), redirect: consent.redirect))
        }
    }

    private static func redirect(_ answer: IETF.RFC.`3986`.URI) throws(OAuth::OAuth.Error) -> IETF.RFC.`6749`.Authorization.Redirect {
        do throws(IETF.RFC.`6749`.Error) {
            return try IETF.RFC.`6749`.Authorization.Redirect(uri: answer)
        } catch {
            throw .message(error)
        }
    }
}
