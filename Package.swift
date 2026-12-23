// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Wristcrew",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "WristcrewCore", targets: ["WristcrewCore"]),
        .executable(name: "WristcrewDemo", targets: ["WristcrewDemo"])
    ],
    targets: [
        .target(name: "WristcrewCore"),
        .executableTarget(name: "WristcrewDemo", dependencies: ["WristcrewCore"]),
        .testTarget(name: "WristcrewCoreTests", dependencies: ["WristcrewCore"])
    ]
)
