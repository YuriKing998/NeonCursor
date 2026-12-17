// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NeonCursor",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "NeonCursor", targets: ["NeonCursor"])],
    targets: [.executableTarget(name: "NeonCursor")]
)
