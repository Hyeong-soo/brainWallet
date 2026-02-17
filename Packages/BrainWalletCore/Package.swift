// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BrainWalletCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "BrainWalletCore",
            targets: ["BrainWalletCore"]
        ),
    ],
    targets: [
        .target(
            name: "BrainWalletCore",
            resources: [
                .copy("Resources/Wordlists"),
            ]
        ),
        .testTarget(
            name: "BrainWalletCoreTests",
            dependencies: ["BrainWalletCore"]
        ),
    ]
)
