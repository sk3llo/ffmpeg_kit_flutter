// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 min prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-min"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "e19b6f19ea80640f806a889b45a33bea0ca15873fdd83692bb17133f40314a6e"),
    ("libavcodec", "52528e72b3832cf0d7898b9e84a634232997474fd43c8321cbe251101d37fc9a"),
    ("libavdevice", "2cf3605cbd3df8f0121917d201f4c776801856435b44200cbe06c7bb6b537fde"),
    ("libavfilter", "998dfca94cc5235f5442f0f4c4b1b32449886e2da4f0cbf8719bbe6a065c86e6"),
    ("libavformat", "367ef9c02c9e3ee52f686a64a06f62b33592216b5c27c6e35470876225903bab"),
    ("libavutil", "d3472c07ccd698340b823f26504a5cb732915e395e31e83706a87a863b064b48"),
    ("libswresample", "42c35ac955f20c318e2e935e4d080664e2e74d3ac37394ee741667483f1f4429"),
    ("libswscale", "0cddd9c953b862be740b4c284cabc616999847932a809685b87f875710dc38d7"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_min",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-min", targets: ["ffmpeg_kit_flutter_new_min"])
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
            name: "ffmpeg_kit_flutter_new_min",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_min")
            ]
        )
    ]
)
