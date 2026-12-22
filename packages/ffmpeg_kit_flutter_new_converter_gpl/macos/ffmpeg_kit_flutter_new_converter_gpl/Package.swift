// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 converter-gpl prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-converter-gpl"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "ff695b90462b588b1be78a9aa058924de19eb18935e2afeb81a80ba98b9de52b"),
    ("libavcodec", "2a4380be465ee651482934c38d95f23c9c622fd12d119d16e6e0969e86c4fc73"),
    ("libavdevice", "585e4339c6ba9168941ddb91f2772460484867c6a1fa7783ac452129c4f23f11"),
    ("libavfilter", "3d07931aff82ad1cf709ae6ebaf7df38b7cc1584ac14c2893f1d9190797ecb5b"),
    ("libavformat", "a62c47185b040388adf3236ec656a7f5e6584e11d7af115dfc52b62974859fd9"),
    ("libavutil", "8ab8c532ef0e2ac100e1be3d6391d791e11174a6c656c4cd96149eed7e38341f"),
    ("libswresample", "033885bf93df9f8b73f1453c892b75d1bb372a0eabcfb0281c9d1a86a9acaf8b"),
    ("libswscale", "06bf6ba3a9e80407d9477ae90a6a1809ed40cb79ea5269ba7b2c08286222643b"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_converter_gpl",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-converter-gpl", targets: ["ffmpeg_kit_flutter_new_converter_gpl"])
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
            name: "ffmpeg_kit_flutter_new_converter_gpl",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_converter_gpl")
            ]
        )
    ]
)
