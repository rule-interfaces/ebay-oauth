import Byte_Test_Support
public import Ebay_OAuth
import IETF_RFC_9110

extension Ebay.OAuth {
    public static func invented(in environment: Environment = .sandbox, over client: HTTP.Client, wall: Clock.Wall) throws(IETF.RFC.`6749`.Error) -> Self {
        Self(
            in: environment,
            as: try IETF.RFC.`6749`.Client.Identifier("client-invented"),
            secret: OAuth::OAuth.Hidden(try IETF.RFC.`6749`.Client.Secret("secret-invented")),
            over: client,
            wall: wall
        )
    }

    public static func invented(
        in environment: Environment = .sandbox,
        granting response: IETF.RFC.`6749`.Token.Response,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        let content = response.encoded().map(Byte.init(bitPattern:))
        return try invented(in: environment, over: .answered { _ in IETF.RFC.`9110`.Message.Response(status: .ok, content: content) }, wall: wall)
    }

    public static func invented(
        in environment: Environment = .sandbox,
        refusing error: IETF.RFC.`6749`.Token.Error,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        let content = error.encoded().map(Byte.init(bitPattern:))
        return try invented(in: environment, over: .answered { _ in IETF.RFC.`9110`.Message.Response(status: error.status(), content: content) }, wall: wall)
    }
}
