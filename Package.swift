// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GLMQuotaBar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "GLMQuotaBar",
            path: "Sources/GLMQuotaBar"
        )
    ],
    swiftLanguageVersions: [.v5]
)
