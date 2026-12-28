// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ebay-oauth",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Ebay OAuth", targets: ["Ebay OAuth"]),
        .library(name: "Ebay OAuth Signature", targets: ["Ebay OAuth Signature"]),
        .library(name: "Ebay OAuth Test Support", targets: ["Ebay OAuth Test Support"]),
    ],
    traits: [
        .trait(name: "Signature", description: "Ebay OAuth Signature: the signature that eBay asks on some calls for sellers in the EU and the UK")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/ebay-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8017", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8032", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9207", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9421", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9530", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9651", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/oauth", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/secret", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-url", branch: "main"),
    ],
    targets: [
        .target(
            name: "Ebay OAuth",
            dependencies: [
                .product(name: "Clock Concurrency", package: "clock"),
                .product(name: "Ebay", package: "ebay-publications"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 9207", package: "ietf-rfc-9207"),
                .product(name: "OAuth", package: "oauth"),
                .product(name: "Secret", package: "secret"),
                .product(name: "Time", package: "time"),
                .product(name: "WHATWG URL Form Encoding", package: "whatwg-url"),
            ]
        ),
        .target(
            name: "Ebay OAuth Signature",
            dependencies: [
                .target(name: "Ebay OAuth"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Signature"])),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Signature"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["Signature"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 8032", package: "ietf-rfc-8032", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9421", package: "ietf-rfc-9421", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9530", package: "ietf-rfc-9530", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9651", package: "ietf-rfc-9651", condition: .when(traits: ["Signature"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Signature"])),
            ]
        ),
        .target(
            name: "Ebay OAuth Test Support",
            dependencies: [
                .target(name: "Ebay OAuth"),
                .product(name: "Byte Test Support", package: "byte"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Ebay OAuth Tests",
            dependencies: [
                .target(name: "Ebay OAuth"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Clock Concurrency", package: "clock"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749"),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "OAuth", package: "oauth"),
                .product(name: "Random", package: "random"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Ebay OAuth Signature Tests",
            dependencies: [
                .target(name: "Ebay OAuth"),
                .target(name: "Ebay OAuth Signature"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Signature"])),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Signature"])),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["Signature"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 8032", package: "ietf-rfc-8032", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9421", package: "ietf-rfc-9421", condition: .when(traits: ["Signature"])),
                .product(name: "IETF RFC 9651", package: "ietf-rfc-9651", condition: .when(traits: ["Signature"])),
                .product(name: "ISO 8825-1", package: "iso-8825-1", condition: .when(traits: ["Signature"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Signature"])),
            ]
        ),
        .testTarget(
            name: "Ebay OAuth Test Support Tests",
            dependencies: [
                .target(name: "Ebay OAuth"),
                .target(name: "Ebay OAuth Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
