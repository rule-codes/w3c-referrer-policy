// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "w3c-referrer-policy",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "W3C Referrer Policy", targets: ["W3C Referrer Policy"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c-publications", branch: "main")
    ],
    targets: [
        .target(
            name: "W3C Referrer Policy",
            dependencies: [
                .product(name: "W3C", package: "w3c-publications")
            ]
        ),
        .testTarget(
            name: "W3C Referrer Policy Tests",
            dependencies: [
                .target(name: "W3C Referrer Policy")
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
