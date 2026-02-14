// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FreeInfoApp",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FreeInfoApp",
            targets: ["FreeInfoApp"]
        ),
    ],
    targets: [
        .target(
            name: "FreeInfoApp",
            path: "Sources"
        ),
        .testTarget(
            name: "FreeInfoAppTests",
            dependencies: ["FreeInfoApp"],
            path: "Tests"
        ),
    ]
)
