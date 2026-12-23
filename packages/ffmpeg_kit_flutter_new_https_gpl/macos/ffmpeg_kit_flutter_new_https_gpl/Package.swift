// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 https-gpl prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-https-gpl"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "1666f3d36341cec765a98b649e87acaf03ac4f08ebc0b30ad5eb75b856f0a7ae"),
    ("libavcodec", "73acd6e8259ca790667e884c33fab301aeaf2613bffe8c90d6a7089e1d9bfc81"),
    ("libavdevice", "5e5e9defb1432bdc662d667ef19f43a6ae64243a87368c2003f799c2b8c6928e"),
    ("libavfilter", "c71955b9647e157bf3a58950fb595eb207110c128cbecb7dcaf70a1d4d9ade28"),
    ("libavformat", "91d214f7365137b5bc0e48cad6a712b185ebf653f7332ae77cb0b91825d1b6bc"),
    ("libavutil", "932ddb9b18463a16aa7610493061e0a02c32068d97c7dff12056db98e83c219a"),
    ("libswresample", "b3a4722b456a02e4fb896aa887113876673a9cb7bcdd65c30eabed8450ac0eca"),
    ("libswscale", "2b843f1b4093b7203d29690560b3e87689e9ed3416c84007548deebc4a3b1f9d"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_https_gpl",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-https-gpl", targets: ["ffmpeg_kit_flutter_new_https_gpl"])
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
            name: "ffmpeg_kit_flutter_new_https_gpl",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_https_gpl")
            ]
        )
    ]
)
