// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "YunleIcons",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "YunleIcons", targets: ["YunleIcons"]),
    ],
    targets: [
        .target(
            name: "YunleIcons",
            path: "packages/apple/Sources/YunleIcons",
            resources: [.copy("Resources/AppIcons")]
        ),
        .testTarget(
            name: "YunleIconsTests",
            dependencies: ["YunleIcons"],
            path: "packages/apple/Tests/YunleIconsTests"
        ),
    ]
)
