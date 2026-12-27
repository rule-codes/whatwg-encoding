// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "whatwg-encoding",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "WHATWG Encoding",
            targets: ["WHATWG Encoding"]
        )
    ],
    traits: [
        .trait(
            name: "Multibyte",
            description: "The Chinese, Japanese and Korean encodings, with 210 KB of index tables"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/whatwg-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
    ],
    targets: [
        .target(
            name: "WHATWG Encoding",
            dependencies: [
                .product(name: "WHATWG", package: "whatwg-publications"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),
        .executableTarget(name: "WHATWG Encoding Generator"),
        .testTarget(
            name: "WHATWG Encoding Tests",
            dependencies: [
                .target(name: "WHATWG Encoding"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(
                    name: "NIST FIPS 180",
                    package: "nist-fips-180",
                    condition: .when(traits: ["Multibyte"])
                ),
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
