// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ProjectDesk",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "DeskCore", targets: ["DeskCore"]),
        .executable(name: "DeskDemo", targets: ["DeskDemo"])
    ],
    targets: [
        .target(name: "DeskCore"),
        .executableTarget(name: "DeskDemo", dependencies: ["DeskCore"]),
        .testTarget(name: "DeskCoreTests", dependencies: ["DeskCore"])
    ]
)
