// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1 video prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1-video"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "3aa3034d00f9fa572cd07f9302f9b918b3159063f72a195023a5fda7723c0791"),
    ("libavcodec", "9780a56195b1281536719226e6cdab0c86e81457b44ee5ef15201eb764c9d6db"),
    ("libavdevice", "70fbc4cd3da4f077e775ef4fa9169bb66a6baf10f6cb322b7cb11f9219edbc86"),
    ("libavfilter", "e7129a4c7fe9a8f21df97eabc1b0d4a5256c408c432b547d4fa74e6f30e86962"),
    ("libavformat", "262d92bcaa5a49ce2cd857771391241ebebc6d941b5792fd6d31b7877b733916"),
    ("libavutil", "6ebd01eb7a7c1f6181b3d00e8b75a6ea73807eceec8bfa0f0753964cd29fc92a"),
    ("libswresample", "69ee0740162399f41c55c8cbcc3d2e28a69155c5dc4be06ea52f0c1f33d6fcd1"),
    ("libswscale", "87e913a43ab979c80863c47bbcd4bdeff1eeed707a1eeb3f4ac60ed74a1384e1"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_video",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-video", targets: ["ffmpeg_kit_flutter_new_video"])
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
            name: "ffmpeg_kit_flutter_new_video",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_video")
            ]
        )
    ]
)
