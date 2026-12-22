// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 https prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-https"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "c1018abce493ee4e440a141bd59f7a6957359c7b33e2ba8f0f23a3edb54ff556"),
    ("libavcodec", "6f523e397b08e2ba00d32e4889e17bc26d222d8c2cb67bdebc2a3bb776ab0e56"),
    ("libavdevice", "05de6e344a5d8775a8213f5184f1ddc524f28c5617977d9a1ab2e90397d36b60"),
    ("libavfilter", "0ceac54ebfa81a63476e68af3f7dd3ee6fdfa5b9aa9550b731edd5797755bd48"),
    ("libavformat", "473e93503897dd3041d2129aca87e5a71fbb73f775c3f22a0e969c934373b007"),
    ("libavutil", "b401b03c198dbd6fe3e7e127a855985b64093cfb4e120e71d410ae2440be1320"),
    ("libswresample", "f404b1004d44d42dd96efb7a01b7b5ef62589df916409475f2d07affc79a35f5"),
    ("libswscale", "7faa674915c998f07b049a14730e92edd276a830aa23e49bab3f5de85c6c3d86"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_https",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-https", targets: ["ffmpeg_kit_flutter_new_https"])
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
            name: "ffmpeg_kit_flutter_new_https",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_https")
            ]
        )
    ]
)
