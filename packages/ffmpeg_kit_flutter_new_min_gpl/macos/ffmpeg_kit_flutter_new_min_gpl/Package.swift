// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 min-gpl prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-min-gpl"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "e744d9af5a656353ffe896ea8dd638a9b20bb2f60179280d50794f001c4c639b"),
    ("libavcodec", "3d2815b426249c99aba8adca2242ae5ba25ad97f7ef4d9359c9a0b01c1412218"),
    ("libavdevice", "a17cab6509c6d3a38cd4adb66d860863983c03bf60ec244df7bbea9af18c39fc"),
    ("libavfilter", "bde117a759a8016b5d8ae180d5b2ec573bbab983482beb09e2087b36c9ac2e65"),
    ("libavformat", "39371ac14000d7e996d6321d3dd6c19296221583309f3d7b2aaf5d21c25d5e8c"),
    ("libavutil", "6088f901056618cc1e5ed0a823b1cbeafbda0f032cdf4ccb1776bdfd5cd3509c"),
    ("libswresample", "f997d69564666258030c8eb9b9093cb921a86d388946235b973505a54fde40b4"),
    ("libswscale", "bc03356eb7ee3e063d43f8b0cb4e7c4a88b4d1afc5b8dcea695a2879c568c495"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_min_gpl",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-min-gpl", targets: ["ffmpeg_kit_flutter_new_min_gpl"])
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
            name: "ffmpeg_kit_flutter_new_min_gpl",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_min_gpl")
            ]
        )
    ]
)
