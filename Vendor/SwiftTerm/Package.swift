// swift-tools-version:5.7

// Vendored copy of the SwiftTerm fork (`mterm` branch @ 111c89d), trimmed to
// the library target so it builds with Xcode 14 / Swift 5.7 on macOS 12.
import PackageDescription

let package = Package(
    name: "SwiftTerm",
    platforms: [.macOS(.v11), .iOS(.v14)],
    products: [
        .library(name: "SwiftTerm", targets: ["SwiftTerm"]),
    ],
    targets: [
        .target(
            name: "SwiftTerm",
            path: "Sources/SwiftTerm",
            exclude: ["Mac/README.md"],
            resources: [.process("Apple/Metal/Shaders.metal")]),
    ],
    swiftLanguageVersions: [.v5])
