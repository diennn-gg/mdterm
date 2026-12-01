// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "MDTerm",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "MDTerm", targets: ["MDTerm"]),
    ],
    dependencies: [
        // Fork of SwiftTerm with reflow made per-terminal configurable (off for
        // shell prompts, on for foreground programs), deferrable child PTY
        // resizes, configurable foreground/highlight colors for OSC 8 links,
        // manual selections that survive output while mouse tracking is off,
        // a saved cursor that survives lowering the scrollback limit, and
        // Sixel/iTerm2 images that erasing or printing over their cells removes.
        // The pinned revision is the tip of the fork's `mterm` branch. See the
        // dependency notes in CLAUDE.md before updating it.
        .package(path: "Vendor/SwiftTerm"),
        .package(url: "https://github.com/sparkle-project/Sparkle",
                 exact: "2.9.4"),
    ],
    targets: [
        .executableTarget(
            name: "MDTerm",
            dependencies: [
                .product(name: "SwiftTerm", package: "SwiftTerm"),
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            // The Nerd Font that sidebar text falls back to (SidebarFont), and
            // the app icon (embedded by package.sh; set at runtime when the
            // binary runs unbundled from .build).
            resources: [
                .copy("Resources/JetBrainsMonoNerdFontMono-Regular.ttf"),
                .copy("Resources/AppIcon.icns"),
            ]),
        .testTarget(name: "MDTermTests", dependencies: ["MDTerm"]),
    ])
