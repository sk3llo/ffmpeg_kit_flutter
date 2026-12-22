import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/level.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/media_information_session.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/return_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reports FFmpeg version and platform', (tester) async {
    final version = await FFmpegKitConfig.getFFmpegVersion();
    final platform = await FFmpegKitConfig.getPlatform();
    debugPrint('FFmpeg version: $version, platform: $platform');
    expect(version, isNotNull);
    // ffmpeg-kit reports the upstream tag name, e.g. "n9.1"
    expect(version, contains('9.1'));
  });

  testWidgets('a finished session has no messages in transmit',
      (tester) async {
    final session = await FFmpegKit.execute(
        '-hide_banner -f lavfi -i sine=duration=0.1 -f null -');
    await session.getAllLogs();
    expect(await session.thereAreAsynchronousMessagesInTransmit(), isFalse);
  });

  testWidgets('encodes video with mpeg4 (built-in encoder)', (tester) async {
    final tmp = await getTemporaryDirectory();
    // On sandboxed macOS the temp directory may not exist yet.
    Directory(tmp.path).createSync(recursive: true);
    final out = '${tmp.path}/spm_test.mp4';
    final file = File(out);
    if (file.existsSync()) file.deleteSync();

    final session = await FFmpegKit.execute(
        '-y -f lavfi -i testsrc=duration=1:size=320x240:rate=10 '
        '-c:v mpeg4 $out');
    final rc = await session.getReturnCode();
    final logs = await session.getAllLogsAsString();
    expect(ReturnCode.isSuccess(rc), isTrue,
        reason: 'ffmpeg failed (rc=$rc): $logs');
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(1000));
  });

  testWidgets('ffprobe reads the encoded file', (tester) async {
    final tmp = await getTemporaryDirectory();
    final out = '${tmp.path}/spm_test.mp4';
    final session = await FFprobeKit.getMediaInformation(out);
    final info = session.getMediaInformation();
    expect(info, isNotNull);
    final streams = info!.getStreams();
    expect(streams, isNotEmpty);
    expect(streams.first.getCodec(), 'mpeg4');
  });

  // More sessions than the session history holds (10), each running for about
  // 2 s, so the first ones leave the history before they complete.
  testWidgets('every executeAsync session gets its complete callback, once',
      (tester) async {
    const count = 12;
    final started = <FFmpegSession>[];
    final completed = <FFmpegSession>[];
    final allCompleted = Completer<void>();
    for (var i = 0; i < count; i++) {
      started.add(await FFmpegKit.executeAsync(
        '-hide_banner -re -f lavfi -i sine=duration=2 -f null -',
        (session) {
          completed.add(session);
          if (completed.length == count && !allCompleted.isCompleted) {
            allCompleted.complete();
          }
        },
      ));
    }

    await allCompleted.future.timeout(const Duration(seconds: 60));
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(completed, hasLength(count));
    for (final session in started) {
      expect(completed, contains(same(session)));
    }
  });

  testWidgets('every session of a batch started at once completes or fails',
      (tester) async {
    const count = 12;
    final outcomes = <int, String>{};
    final allDone = Completer<void>();
    void record(int i, String outcome) {
      expect(outcomes, isNot(contains(i)));
      outcomes[i] = outcome;
      if (outcomes.length == count && !allDone.isCompleted) {
        allDone.complete();
      }
    }

    // Not awaited one by one: all 12 sessions are created before the first is
    // started, so the 10-session history has dropped the first two by then.
    await Future.wait([
      for (var i = 0; i < count; i++)
        FFmpegKit.executeAsync(
          '-hide_banner -f lavfi -i sine=duration=0.1 -f null -',
          (session) => record(i, 'completed'),
        ).then((_) {}, onError: (Object _) => record(i, 'failed')),
    ]);

    await allDone.future.timeout(const Duration(seconds: 60));
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(outcomes, hasLength(count));
    expect(outcomes.values, everyElement('completed'));
  });

  testWidgets('a session the app holds stays findable after 10 newer ones',
      (tester) async {
    const command = '-hide_banner -f lavfi -i sine=duration=0.1 -f null -';
    final first = await FFmpegKit.execute(command);
    for (var i = 0; i < 10; i++) {
      await FFmpegKit.execute(command);
    }
    expect(ReturnCode.isSuccess(await first.getReturnCode()), isTrue);
  });

  testWidgets('a session read back keeps an argument with a space whole',
      (tester) async {
    const arguments = [
      '-hide_banner', '-f', 'lavfi', '-i', 'sine=duration=0.1',
      '-metadata', 'title=two words', '-metadata', 'comment=say "hi"',
      '-f', 'null', '-',
    ];
    final session = await FFmpegKit.executeWithArguments(arguments);
    expect(ReturnCode.isSuccess(await session.getReturnCode()), isTrue);

    final readBack =
        await FFmpegKitConfig.getSession(session.getSessionId()!);
    expect(readBack?.getArguments(), arguments);
    final listed = (await FFmpegKitConfig.getSessions()).firstWhere(
        (listed) => listed.getSessionId() == session.getSessionId());
    expect(listed.getArguments(), arguments);
  });

  testWidgets('a debug log level delivers lines above info', (tester) async {
    await FFmpegKitConfig.setLogLevel(Level.avLogDebug);
    try {
      final session = await FFmpegKit.execute(
          '-f lavfi -i sine=duration=0.1 -f null -');
      final levels = [
        for (final log in await session.getAllLogs()) log.getLevel()
      ];
      expect(levels.where((level) => level > Level.avLogInfo), isNotEmpty,
          reason: 'levels: ${levels.toSet()}');
    } finally {
      await FFmpegKitConfig.setLogLevel(Level.avLogInfo);
    }
  });

  testWidgets('the statistics size is right past 2 GiB', (tester) async {
    // 1920x1080 rgb24 is 6 220 800 bytes a frame; 420 frames are 2 612 736 000.
    final session = await FFmpegKit.execute(
        '-hide_banner -y -f lavfi -i color=c=black:s=1920x1080:r=30 '
        '-frames:v 420 -pix_fmt rgb24 -c:v rawvideo -f rawvideo '
        '${Platform.isWindows ? 'NUL' : '/dev/null'}');
    expect(ReturnCode.isSuccess(await session.getReturnCode()), isTrue);
    final sizes = [
      for (final statistics in await session.getAllStatistics())
        statistics.getSize()
    ];
    expect(sizes, isNotEmpty);
    expect(sizes.last, 2612736000, reason: 'sizes: $sizes');
  });

  testWidgets('a session that runs after leaving the history keeps its logs',
      (tester) async {
    final logs = <String>[];
    var statistics = 0;
    final completed = Completer<void>();
    final session = await FFmpegSession.create(
      ['-hide_banner', '-f', 'lavfi', '-i', 'sine=duration=1', '-f', 'null', '-'],
      (_) => completed.complete(),
      (log) => logs.add(log.getMessage()),
      (_) => statistics++,
    );
    await _pushOutOfHistory();

    await FFmpegKitConfig.asyncFFmpegExecute(session);
    await completed.future.timeout(const Duration(seconds: 60));
    final kept = await session.getAllLogs();
    final keptStatistics = await session.getAllStatistics();
    final atCompletion = logs.length;
    final waited = Stopwatch()..start();
    final arrived = await _until(() => logs.length >= kept.length);
    if (arrived && atCompletion < kept.length) {
      debugPrint('${kept.length - atCompletion} of ${kept.length} log lines '
          'reached the callback after completion; waited '
          '${waited.elapsedMilliseconds} ms');
    }

    expect(kept, isNotEmpty);
    final missing = kept.skip(logs.length).map((log) => log.getMessage());
    expect(arrived, isTrue,
        reason: 'the callback got ${logs.length} of the ${kept.length} lines '
            'the session kept, and none more in '
            '${waited.elapsedMilliseconds} ms; missing: ${missing.toList()}');
    expect(kept.map((log) => log.getMessage()), logs);
    expect(keptStatistics, isNotEmpty);
    expect(keptStatistics, hasLength(statistics));
  });

  testWidgets(
      'a media information session that runs after leaving the history '
      'has its information', (tester) async {
    final completed = Completer<MediaInformationSession>();
    final session = await MediaInformationSession.create(
      ['-v', 'error', '-hide_banner', '-print_format', 'json', '-show_format',
        '-show_streams', '-f', 'lavfi', '-i', 'sine=duration=1'],
      completed.complete,
    );
    await _pushOutOfHistory();

    await FFmpegKitConfig.asyncGetMediaInformationExecute(session);
    await completed.future.timeout(const Duration(seconds: 60));

    expect(session.getMediaInformation()?.getStreams(), isNotEmpty);
  });
}

// Creates 10 sessions, as many as the session history holds, so it drops every
// older one.
Future<void> _pushOutOfHistory() async {
  for (var i = 0; i < 10; i++) {
    await FFmpegSession.create(['-version']);
  }
}

/// Whether [done] held within 5 s.
Future<bool> _until(bool Function() done) async {
  for (var i = 0; i < 50 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  return done();
}
