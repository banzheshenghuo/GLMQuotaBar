// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "zFloatingBall",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "zFloatingBall",
            path: "Sources/zFloatingBall"
        )
    ],
    swiftLanguageVersions: [.v5]
)
