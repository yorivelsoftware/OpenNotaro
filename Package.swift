// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "OpenNotaro",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "OpenNotaro", targets: ["OpenNotaro"])],
    targets: [.executableTarget(name: "OpenNotaro", resources: [.process("Resources")])]
)
