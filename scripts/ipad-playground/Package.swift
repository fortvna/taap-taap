// swift-tools-version: 5.9

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Taap Taap",
    platforms: [.iOS("17.0")],
    products: [
        .iOSApplication(
            name: "Taap Taap",
            targets: ["AppModule"],
            bundleIdentifier: "com.fortvna.taaptaap",
            displayVersion: "2.0.0",
            bundleVersion: "2",
            appIcon: .asset("AppIcon"),
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [.pad],
            supportedInterfaceOrientations: [
                .portrait, .landscapeLeft, .landscapeRight,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            dependencies: ["TaapTaapCore"],
            path: "App",
            resources: [.process("Resources/Assets.xcassets"), .process("Resources/Feedback.xcassets")]
        ),
        .target(name: "TaapTaapCore")
    ]
)
