// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "mbedtls",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "mbedtls",
            targets: ["mbedtls"]
        ),
    ],
    targets: [
        .binaryTarget(
            name: "mbedtls",
            path: "Prebuilt/mbedtls.xcframework"
        ),
    ]
)
