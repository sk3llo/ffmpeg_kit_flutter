import 'package:ffmpeg_kit_flutter_new_platform_interface/fake_ffmpeg_kit_platform.dart';
import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';

/// Runs a session against the fake and prints what the native side would
/// report.
Future<void> main() async {
  final fake = FakeFFmpegKitPlatform()..completeOnExecute = false;
  FFmpegKitPlatform.instance = fake;
  final platform = FFmpegKitPlatform.instance;

  platform.events.listen((event) {
    switch (event) {
      case FFmpegKitLogEvent(:final log):
        print('log: ${log.message}');
      case FFmpegKitStatisticsEvent(:final statistics):
        print('progress: ${statistics.time} ms');
      case FFmpegKitCompleteEvent(:final sessionId):
        print('session $sessionId finished');
    }
  });

  print('FFmpeg ${await platform.ffmpegKitConfigGetFFmpegVersion()}');
  final session = PlatformSession.fromMap(
    (await platform.abstractSessionCreateFFmpegSession([
      '-i',
      'in.mp4',
      'out.mp4',
    ]))!,
  );
  await platform.ffmpegKitConfigAsyncFFmpegExecute(session.sessionId);

  fake
    ..emitLog(session.sessionId, 'frame=  10 fps=25')
    ..emitStatistics(
      PlatformStatistics(sessionId: session.sessionId, time: 400),
    )
    ..completeSession(session.sessionId);

  print(
    'return code: '
    '${await platform.abstractSessionGetReturnCode(session.sessionId)}',
  );
}
