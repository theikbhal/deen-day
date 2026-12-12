// swift-tools-version:5.9
import PackageDescription
let package = Package(
    name: "DeenDay",
    platforms: [.macOS(.v13)],
    targets: [.executableTarget(name: "DeenDay", path: "Sources/DeenDay")]
)
