// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Tilt",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "TiltCore"),
        .executableTarget(name: "Tilt", dependencies: ["TiltCore"]),
        .testTarget(name: "TiltCoreTests", dependencies: ["TiltCore"]),
    ]
)
