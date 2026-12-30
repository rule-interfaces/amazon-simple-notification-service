// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "amazon-simple-notification-service",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Amazon Simple Notification Service", targets: ["Amazon Simple Notification Service"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/amazon-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5280", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-7468", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8017", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9525", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8825-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/tls", branch: "main"),
    ],
    targets: [
        .target(
            name: "Amazon Simple Notification Service",
            dependencies: [
                .product(name: "Amazon", package: "amazon-publications"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280"),
                .product(name: "IETF RFC 7468", package: "ietf-rfc-7468"),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "IETF RFC 9525", package: "ietf-rfc-9525"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825-1", package: "iso-8825-1"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "TLS", package: "tls"),
            ]
        ),
        .testTarget(
            name: "Amazon Simple Notification Service Tests",
            dependencies: [
                .target(name: "Amazon Simple Notification Service"),
                .product(name: "Byte", package: "byte"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280"),
                .product(name: "IETF RFC 7468", package: "ietf-rfc-7468"),
                .product(name: "IETF RFC 8017", package: "ietf-rfc-8017"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "ISO 8824-1", package: "iso-8824-1"),
                .product(name: "ISO 8825-1", package: "iso-8825-1"),
                .product(name: "JSON", package: "json"),
                .product(name: "TLS", package: "tls"),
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
