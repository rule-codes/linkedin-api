// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "linkedin-api",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "LinkedIn API", targets: ["LinkedIn API"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/linkedin", branch: "main", traits: ["HTTPClient"])
    ],
    targets: [
        .target(
            name: "LinkedIn API",
            dependencies: [
                .product(name: "LinkedIn", package: "linkedin"),
                .product(name: "LinkedIn HTTP Client", package: "linkedin"),
            ]
        )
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
