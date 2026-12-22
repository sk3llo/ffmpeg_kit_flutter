// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// FFmpeg 9.1.1 full prebuilt binaries.
// Each zip contains one combined XCFramework with ios-arm64 (arm64e dropped, #164),
// ios-arm64_x86_64-simulator and macos-arm64_x86_64 slices, each with its dSYM.
// URLs and checksums are regenerated on every native FFmpeg release.
let ffmpegTag = "9.1.1-full"
let ffmpegBase = "https://github.com/sk3llo/ffmpeg_kit_flutter/releases/download/\(ffmpegTag)"
let ffmpegLibs: [(name: String, checksum: String)] = [
    ("ffmpegkit", "fcac19342a4cf2b1a442238d28e046c5a827fed867943783029b8b180381bac6"),
    ("libavcodec", "c11fc82d13e1c48589496ca5a2dc5374610fc53182fa36fffd4cc8e9d42cad1e"),
    ("libavdevice", "bd254d163c3297253e5d454d16617b06b8bf51e8336dfd2fd70a2ae370fa4ab6"),
    ("libavfilter", "f47aea4b9acc44d328bc2f990327a19721d41df645e219093d977e16f08caf20"),
    ("libavformat", "7f31623d42898d076921902c0d0aa520d0212ca3fb8909771a08af124a7a2538"),
    ("libavutil", "c9990c7e26c6f9b53aeefb23cb248f970e10070194c62b0a20fe51fa6083664a"),
    ("libswresample", "e4bdecf5ce29f9bcbdf049ea5fdbd6c11fb1345adc644d554b47bfd89e033598"),
    ("libswscale", "f4a2ded6c901bdcaaf93fe9d5d762136c9b35eb84099a877c8e7aed05b5bd044"),
]

let package = Package(
    name: "ffmpeg_kit_flutter_new_full",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(name: "ffmpeg-kit-flutter-new-full", targets: ["ffmpeg_kit_flutter_new_full"])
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
            name: "ffmpeg_kit_flutter_new_full",
            dependencies: ffmpegLibs.map { .target(name: $0.name) } + [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            cSettings: [
                .headerSearchPath("include/ffmpeg_kit_flutter_new_full")
            ]
        )
    ]
)
