// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "mic-guard",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "MicGuardCore"),
        .executableTarget(name: "mic-guard", dependencies: ["MicGuardCore"]),
        .testTarget(name: "MicGuardCoreTests", dependencies: ["MicGuardCore"]),
    ]
)
