// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Works",
    platforms: [.macOS("15.0")],
    targets: [
        .executableTarget(name: "Works", path: "Sources"),
        .testTarget(name: "WorksTests", dependencies: ["Works"]),
    ]
)
