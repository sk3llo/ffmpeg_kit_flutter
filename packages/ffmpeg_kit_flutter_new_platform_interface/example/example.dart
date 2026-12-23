import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';

/// An implementation that answers without the native FFmpegKit libraries.
class FakeFFmpegKit extends FFmpegKitPlatform {
  @override
  Future<String?> ffmpegKitConfigGetFFmpegVersion() async => 'n9.1';
}

Future<void> main() async {
  FFmpegKitPlatform.instance = FakeFFmpegKit();

  final version = await FFmpegKitPlatform.instance
      .ffmpegKitConfigGetFFmpegVersion();
  print('FFmpeg $version');
}
