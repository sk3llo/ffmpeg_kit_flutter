// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1 min-gpl prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1-min-gpl"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "6407fee3e1386a06e504406184f36a48d7e26f5625013c1acdc6b73ab846cd06"),
    ("libavcodec", "e8980e1a0b47a7c5a04001f331e06b94a54ccc8e945e44f997270fe3440020fc"),
    ("libavdevice", "99b611a4e017e8e7479c6620b2b552f5f40d3dd173af8a83222a5c22ae428c45"),
    ("libavfilter", "8b0871af7a91dd780edf394e1c273b7a334730ff330bc6fbed1e4e46a571b691"),
    ("libavformat", "2e63228c6da1cf458c3d6694f2494939797fc9bac5b2b57fba688406ee5a4f79"),
    ("libavutil", "ea2f81b7280bd8748f401d364681462bb3718e8fe4941a9b48c1718cbd470017"),
    ("libswresample", "93c1745f3e559b8e3a27420df3a997dd5c6ac8b442e3cd3f3d34cd476c450ebe"),
    ("libswscale", "be0f315f16d99231e4d4358429fe804f342acdefad779af167495841f3f4072b"),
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
