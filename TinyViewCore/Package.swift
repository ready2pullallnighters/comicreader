// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TinyViewCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "TinyViewCore", targets: ["TinyViewCore"])
    ],
    targets: [
        .target(name: "TinyViewCore"),
        .testTarget(name: "TinyViewCoreTests", dependencies: ["TinyViewCore"])
    ]
)
