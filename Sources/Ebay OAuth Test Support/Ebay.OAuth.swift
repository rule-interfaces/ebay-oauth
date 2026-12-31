public import Ebay_OAuth
public import HTTP_Client
public import IETF_RFC_6749
import OAuth_Test_Support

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
        try invented(in: environment, over: .granting(response), wall: wall)
    }

    public static func invented(
        in environment: Environment = .sandbox,
        refusing error: IETF.RFC.`6749`.Token.Error,
        wall: Clock.Wall
    ) throws(IETF.RFC.`6749`.Error) -> Self {
        try invented(in: environment, over: .refusing(error), wall: wall)
    }
}
