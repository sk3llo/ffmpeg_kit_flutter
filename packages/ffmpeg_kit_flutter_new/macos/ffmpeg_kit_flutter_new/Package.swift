// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 full-gpl prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-full-gpl"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "47e647eba7c0bdf93aa9584fc30168b6b67006c0f58dc45da636d8a1904dbd54"),
    ("libavcodec", "8ff002ecac87e0322402875a4d573d71f8dfa54cc3eecb485373adeae60c5b41"),
    ("libavdevice", "39962f58245a80468e86a4c9f35e14e65704adda39a788c303665a89aca84d0a"),
    ("libavfilter", "68cf093271a02a14db11406d941b66abf651be0284466f5a86e12c5ddbfd7668"),
    ("libavformat", "19fb96ddf60ea6f42e433813b55571a6e12324f7ca4a2a6326e6099f109fba05"),
    ("libavutil", "327f39116c8409af36b8b87b584ea8151bcc8c9d908a1d6f8327d9c010231a3e"),
    ("libswresample", "107af352d07de4722b727d5abb0d2c633ad57c638ca85263b0ca031e266212d4"),
    ("libswscale", "83ffbbb9e1bd6f44ff1102b8f00cca21d6fc0c74b431005edd2428edfc6caf51"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new", targets: ["ffmpeg_kit_flutter_new"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: ffmpegLibs.map { lib in
        .binaryTarget(
            name: lib.name,
            url: "\(ffmpegBase)/\(lib.name).xcframework.zip",
            checksum: lib.checksum
        )
    } + [
        .target(
            name: "ffmpeg_kit_flutter_new",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new")
            ]
        )
    ]
)
