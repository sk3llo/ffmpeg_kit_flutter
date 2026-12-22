// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 video prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-video"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "3eb100bc7a878d373f5bee3b7ad9e40c00eda1211bfc6a866ca16400ab95f847"),
    ("libavcodec", "93d014a6428dad7b14c5b3c553b96220a3051903e35ed297d13446e898c99fc1"),
    ("libavdevice", "a9e7950d8b7d46a156a94c35a5fa69601b8ea5d7f129a5dfe5f377f3c9902280"),
    ("libavfilter", "1f5b7c20959356051a3446ad7bfcc7d0594c2993fd050dfc304ddc70c8aca634"),
    ("libavformat", "23964db5be8657f6df856123e3eebdfbc47fc42eaee2cd4af83398eca65b7cf4"),
    ("libavutil", "3e2885f8882b74655564898ac5fdaf0c51a686fa0b415e402d006bbb5dd28c24"),
    ("libswresample", "621a463cb7e12b91d5aaedc7d63933c96b5eceba2fb355f565dc3287ffe81879"),
    ("libswscale", "adc86af6a49aa5f7994a19e69d17702d1535af7149902d3c9e8b58c8bccfa097"),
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
