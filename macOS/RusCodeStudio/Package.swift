// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RusCodeStudio",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "RusCodeStudio", targets: ["RusCodeStudio"])
    ],
    targets: [
        .executableTarget(name: "RusCodeStudio")
    ]
)
