// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TheReader",
    defaultLocalization: "pt-BR",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "TheReader", targets: ["TheReader"])],
    targets: [
        .executableTarget(name: "TheReader", resources: [.copy("Resources/help.html"), .copy("Resources/help-en.html"), .copy("Resources/splash.png"), .copy("Resources/theme-icon.png"), .process("Resources/en.lproj"), .process("Resources/pt-BR.lproj")])
    ]
)
