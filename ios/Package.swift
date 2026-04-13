// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LottieSplashscreenPlugin",
    platforms: [.iOS(.v13)],
    products: [
        .library(
            name: "LottieSplashscreenPlugin",
            targets: ["LottieSplashscreenPlugin"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor-swift-pm.git", from: "7.0.0"),
        .package(url: "https://github.com/airbnb/lottie-ios.git", from: "4.5.0")
    ],
    targets: [
        .target(
            name: "LottieSplashscreenPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor-swift-pm"),
                .product(name: "Lottie", package: "lottie-ios")
            ],
            path: "Sources/LottieSplashscreenPlugin"
        )
    ]
)
