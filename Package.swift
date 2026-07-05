// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "swift-string-catalog",
    platforms: [
        .macOS(.v13),
        .macCatalyst(.v16),
        .iOS(.v16),
        .tvOS(.v16),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "StringCatalog",
            targets: ["StringCatalog"]
        ),
    ],
    targets: [
        .target(
            name: "StringCatalog",
        ),
    ]
)
