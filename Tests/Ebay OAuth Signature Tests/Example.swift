#if Signature
    import Byte
    import Ebay_OAuth
    import Ebay_OAuth_Signature
    import IETF_RFC_4648
    import IETF_RFC_8017
    import IETF_RFC_8032
    import IETF_RFC_9110
    import ISO_8825_1
    import Testing

    struct Example: Sendable, CustomTestStringConvertible {
        let testDescription: String
        let secret: String
        let key: String
        let signature: String
        let signer: @Sendable (Example) throws -> Ebay.OAuth.Signer
    }

    extension Example {
        static let body = #"{"hello": "world"}"#.utf8.map(Byte.init(bitPattern:))

        func der() throws -> [UInt8] { try #require(IETF.RFC.`4648`.Base64.decode(secret)).map(\.bitPattern) }

        func field() throws -> IETF.RFC.`9110`.Field.Value { try IETF.RFC.`9110`.Field.Value(key) }

        func edwards() throws -> IETF.RFC.`8032`.Ed25519.PrivateKey { try .init(rawRepresentation: Array(der().suffix(32))) }

        func rsa() throws -> IETF.RFC.`8017`.PrivateKey { try .init(derEncoded: Array(der().dropFirst(24))) }
    }

    extension Example {
        static let edwards = Example(
            testDescription: "Ed25519",
            secret: "MC4CAQAwBQYDK2VwBCIEIJ+DYvh6SEqVTm50DFtMDoQikTmiCqirVv9mWG9qfSnF",
            key: """
                eyJ6aXAiOiJERUYiLCJlbmMiOiJBMjU2R0NNIiwidGFnIjoiSXh2dVRMb0FLS0hlS0Zoa3BxQ05CUSIsImFsZyI6IkEyNTZHQ01LVyIsIml2Ij\
                oiaFd3YjNoczk2QzEyOTNucCJ9.2o02pR9SoTF4g_5qRXZm6tF4H52TarilIAKxoVUqjd8.3qaF0KJN-rFHHm_P.AMUAe9PPduew09mANIZ-O_\
                68CCuv6EIx096rm9WyLZnYz5N1WFDQ3jP0RBkbaOtQZHImMSPXIHVaB96RWshLuJsUgCKmTAwkPVCZv3zhLxZVxMXtPUuJ-ppVmPIv0NzznWCO\
                U5Kvb9Xux7ZtnlvLXgwOFEix-BaWNomUAazbsrUCbrp514GIea3butbyxXLNi6R9TJUNh8V2uan-optT1MMyS7eMQnVGL5rYBULk.9K5ucUqAu\
                0DqkkhgubsHHw
                """,
            signature: "sig1=:ZMUpAejnqrt6POSx02ltx3cT9YODV2r+Cem/BKOagDSfztKOtCsjP/MxZqmY+FVJ3/8E4BL76T9Fjty8oJnsAw==:",
            signer: { try Ebay.OAuth.Signer($0.edwards(), key: $0.field()) }
        )

        static let rsa = Example(
            testDescription: "RSA",
            secret: """
                MIIEvgIBADALBgkqhkiG9w0BAQoEggSqMIIEpgIBAAKCAQEAr4tmm3r20Wd/PbqvP1s2+QEtvpuRaV8Yq40gjUR8y2Rjxa6dpG2GXHbPfvMs8c\
                t+Lh1GH45x28Rw3Ry53mm+oAXjyQ86OnDkZ5N8lYbggD4O3w6M6pAvLkhk95AndTrifbIFPNU8PPMO7OyrFAHqgDsznjPFmTOtCEcN2Z1FpWgc\
                hwuYLPL+Wokqltd11nqqzi+bJ9cvSKADYdUAAN5WUtzdpiy6LbTgSxP7ociU4Tn0g5I6aDZJ7A8Lzo0KSyZYoA485mqcO0GVAdVw9lq4aOT9v6\
                d+nb4bnNkQVklLQ3fVAvJm+xdDOp9LCNCN48V2pnDOkFV6+U9nV5oyc6XI2wIDAQABAoIBAQCUB8ip+kJiiZVKF8AqfB/aUP0jTAqOQewK1kKJ\
                /iQCXBCqpbo360gvdt05H5VZ/RDVkEgO2k73VSsbulqezKs8RFs2tEmU+JgTI9MeQJPWcP6XaKy6LIYs0E2cWgp8GADgoBs8llBq0UhX0Kffgl\
                Ieek3n7Z6Gt4YFge2TAcW2WbN4XfK7lupFyo6HHyWRiYHMMARQXLJeOSdTn5aMBP0PO4bQyk5ORxTUSeOciPJUFktQHkvGbym7KryEfwH8Tks0\
                L7WhzyP60PL3xS9FNOJi9m+zztwYIXGDQuKM2GDsITeD2mI2oHoPMyAD0wdI7BwSVW18p1h+jgfc4dlexKYRAoGBAOVfuiEiOchGghV5vn5NRD\
                NscAFnpHj1QgMr6/UG05RTgmcLfVsI1I4bSkbrIuVKviGGf7atlkROALOG/xRxDLadgBEeNyHL5lz6ihQaFJLVQ0u3U4SB67J0YtVO3R6lXcIj\
                BDHuY8SjYJ7Ci6Z6vuDcoaEujnlrtUhaMxvSfcUJAoGBAMPsCHXte1uWNAqYad2WdLjPDlKtQJK1diCmrqmB2g8QE99hDOHItjDBEdpyFBKOIP\
                +NpVtM2KLhRajjcL9Ph8jrID6XUqikQuVi4J9FV2m42jXMuioTT13idAILanYg8D3idvy/3isDVkON0X3UAVKrgMEne0hJpkPLFYqgetvDAoGB\
                AKLQ6JZMbSe0pPIJkSamQhsehgL5Rs51iX4m1z7+sYFAJfhvN3Q/OGIHDRp6HjMUcxHpHw7U+S1TETxePwKLnLKj6hw8jnX2/nZRgWHzgVcY+s\
                PsReRxNJVf+Cfh6yOtznfX00p+JWOXdSY8glSSHJwRAMog+hFGW1AYdt7w80XBAoGBAImRNUugqapgaEA8TrFxkJmngXYaAqpA0iYRA7kv3S4Q\
                avPBUGtFJHBNULzitydkNtVZ3w6hgce0h9YThTo/nKc+OZDZbgfN9s7cQ75x0PQCAO4fx2P91Q+mDzDUVTeG30mEt2m3S0dGe47JiJxifV9P3w\
                NBNrZGSIF3mrORBVNDAoGBAI0QKn2Iv7Sgo4T/XjNDdl2kZTXqGAk8dOhpUiw/HdM3OGWbhHj2NdCzBliOmPyQtAr770GITWvbAI+IRYyFS7Fn\
                k6ZVVVHsxjtaHy1uJGFlaZzKR4AGNaUTOJMs6NadzCmGPAxNQQOCqoUjn4XRrOjr9w349JooGXhOxbu8nOxX
                """,
            key: """
                eyJ6aXAiOiJERUYiLCJlbmMiOiJBMjU2R0NNIiwidGFnIjoiYVMxUlZybG9UdXdRaDBuRHZDOGJFZyIsImFsZyI6IkEyNTZHQ01LVyIsIml2Ij\
                oiYVRwdE5ubGJqalJCR2dQQiJ9.6ZfgB6dRVjMqrney1nOlJpPm11tDziWFk2RuhwWrCyE.6lKneGYFN_148y3C.7Z0IMkg0e1dBFq4K5QmBoL\
                i6V_cXTDF5rLyFss16j2IJMtdIknHHQn49tmSzjtM1gS04ueruCdBWixuPdzWOpJk-F6BkfslIDvP10WXesb0chGgPqROzWPzYJtZLJDDACFeq\
                LBSRC5aevBYNZIBtbwoOZd9Q0JUAOhaLkeOmJEbnYoJyfDY-XLB9LgySNsE9GM2lo72NmAnjTxFal3Icnqd7pVhbhG5gFvPJbNzZJgNXDKOxV3\
                qJ4kkM6RIdxfuoqXe-8VTVOCUee4P5Ce6bw7wTFrpsZIiaKVb10r4tp7mf90Y2VyxTWMGJVtslI44dA4s8kz8lM_b9GE2jx8MYNOOqt7bJt_AT\
                f87LiwSQ56SPdz0bEpWwYn8gqifj9SjtCyx4EOYQIHFIqbS0oUn8T_TIpvsSgD3RNP2jlFvxZI-9fHOOjhCqQ2_dyAWPWkLPtHERfwPUy5FDR3\
                naKlucjfOKXzuraIqyX8pcZQbkq7ESiyTxZU-trkcvEDquOpJLWElxACYKhCBns00oG-TcOEzrAIBwXZlBMdQR7rLM3QmT3K4a-Yu1VBQ2bl4.\
                FM42Am9AoxNanBs3cFCK0w
                """,
            signature: """
                sig1=:iw11s/s1Vh6/+U5YuJaLQdC+bWNpxWWrKZZ0l3QUv9/s+/0OFKrqg5MVxB0wejD7yRZ6kWcGNcAtIDbbdRllaVMDdjLWnXb043t7fPoi\
                2AMOSMtnf4xktAmhjGsSHEjIrr1q48vl8OGz8hGAGpLY5xaoCdzTaTFz8CZKPt0RmWKXrAuFBobHBgPNfRcH9nTcsqVEuxCxWXZyAL8gb4arS/\
                NJRjrTwBUBxfyPq1sZJR7aZosLEAXLN/2MEfhtmf5nU+EYC0BqzluiaYj46eEZM/AAiqnFEZ876sfk2LjXOEFigxCOqWmSqrHzIVaW4/45+vFP\
                rjNY3YOHHMvu9W+UnA==:
                """,
            signer: { try Ebay.OAuth.Signer($0.rsa(), key: $0.field()) }
        )
    }
#endif
