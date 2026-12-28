public import Clock_Concurrency
public import Ebay
public import HTTP
public import HTTP_Client
import IETF_RFC_3986
public import IETF_RFC_6749
import IETF_RFC_9207
public import OAuth

extension Ebay {
    // UNFROZEN: a login may gain parts
    public struct OAuth: Sendable {
        public let environment: Environment
        public let client: OAuth::OAuth.Client
        let server: OAuth::OAuth.Server

        public init(
            in environment: Environment,
            as identifier: IETF.RFC.`6749`.Client.Identifier,
            secret: OAuth::OAuth.Hidden<IETF.RFC.`6749`.Client.Secret>,
            over client: HTTP.Client,
            wall: Clock.Wall
        ) {
            self.environment = environment
            self.client = OAuth::OAuth.Client(identifier, authentication: .basic(secret))
            self.server = OAuth::OAuth.Server(environment.metadata, over: client, wall: wall)
        }
    }
}

extension Ebay.OAuth.Environment {
    fileprivate var metadata: OAuth::OAuth.Server.Metadata {
        do {
            return OAuth::OAuth.Server.Metadata(
                issuer: try IETF.RFC.`9207`.Issuer(service),
                token: try OAuth::OAuth.Endpoint(service),
                bearers: ["Application Access Token", "User Access Token"]
            )
        } catch {
            preconditionFailure("the address of an environment is an https address with a host")
        }
    }
}

extension Ebay.OAuth {
    public func token(by grant: Grant) async throws(OAuth::OAuth.Error) -> OAuth::OAuth.Token {
        switch grant {
        case .client(let scope):
            let token = try await server.token(as: client, scope: scope)
            return OAuth::OAuth.Token(access: token.access, issued: token.issued, expires: token.expires, scope: token.scope, extensions: token.extensions)

        case .code(let code, let redirect):
            return try await server.token(
                for: [
                    IETF.RFC.`6749`.Parameter(name: "grant_type", value: IETF.RFC.`6749`.Authorization.Grant.Kind.authorizationCode.description),
                    IETF.RFC.`6749`.Parameter(name: "code", value: code.value.description),
                    IETF.RFC.`6749`.Parameter(name: "redirect_uri", value: redirect.name),
                ],
                as: client
            )

        case .refresh(let refresh): return try await server.refresh(refresh, as: client)
        }
    }
}

extension Ebay.OAuth {
    public func credential<Store: OAuth::OAuth.Store.`Protocol`>(
        for scope: IETF.RFC.`6749`.Scope,
        in store: Store = OAuth::OAuth.Store.Memory()
    ) -> OAuth::OAuth.Credential<Store> {
        OAuth::OAuth.Credential(grantedBy: server, to: client, scope: scope, in: store)
    }

    public func credential<Store: OAuth::OAuth.Store.`Protocol`>(
        refreshing refresh: OAuth::OAuth.Hidden<IETF.RFC.`6749`.Token.Refresh>,
        in store: Store = OAuth::OAuth.Store.Memory()
    ) -> OAuth::OAuth.Credential<Store> {
        OAuth::OAuth.Credential(refreshing: refresh, by: server, as: client, in: store)
    }

    public func credential<Store: OAuth::OAuth.Store.`Protocol`>(in store: Store) -> OAuth::OAuth.Credential<Store> {
        OAuth::OAuth.Credential(refreshedBy: server, as: client, in: store)
    }
}
