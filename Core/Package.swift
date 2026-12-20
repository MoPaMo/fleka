// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FlekaCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FlekaCore", targets: ["FlekaCore"]),
    ],
    targets: [
        .target(name: "FlekaCore"),
        .testTarget(name: "FlekaCoreTests", dependencies: ["FlekaCore"]),
    ]
)
