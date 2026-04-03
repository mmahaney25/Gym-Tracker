// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GymTracker",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "GymTracker", targets: ["GymTracker"]),
    ],
    targets: [
        .target(
            name: "GymTracker",
            path: "Sources/GymTracker"
        ),
        .testTarget(
            name: "GymTrackerTests",
            dependencies: ["GymTracker"],
            path: "Tests/GymTrackerTests"
        ),
    ]
)
