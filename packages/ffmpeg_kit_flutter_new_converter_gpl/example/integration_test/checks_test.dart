import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/return_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/checks.dart';

/// Runs checks/checks.txt (codecs, filters, protocols and containers the
/// variant should include) and the session checks, and compares each result
/// with `expected/<variant>-<platform>.txt`. A check that starts passing fails
/// too, so a library that appears or disappears shows up either way. The
/// TLS checks need the network and are in checks_tls_test.dart.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late CheckPaths paths;
  late Map<String, bool>? expected;

  setUpAll(() async {
    paths = await CheckPaths.prepare();
    expected = await loadExpected();
  });

  void expectResult(String name, bool passed, String detail) {
    final want = expected?[name];
    if (want == null) {
      fail(
        'no expected result for $name '
        '(it ${passed ? 'passed' : 'failed'}): $detail',
      );
    }
    expect(
      passed,
      want,
      reason:
          '$name ${passed ? 'passed' : 'failed'}, expected '
          '${want ? 'PASS' : 'FAIL'}: $detail',
    );
  }

  group('checks', () {
    late List<Check> checks;
    setUpAll(() async => checks = await loadChecks('checks.txt'));

    testWidgets('every check gives its expected result', (tester) async {
      final unexpected = <String>[];
      for (final check in checks) {
        final result = await runCheck(check, paths);
        final want = expected?[check.name];
        final line =
            '${check.name}: ${result.passed ? 'PASS' : 'FAIL'}'
            ' rc=${result.returnCode}';
        // ignore: avoid_print
        print('FFKCHECK $line');
        if (want != result.passed) {
          unexpected.add(
            '$line, expected '
            '${want == null
                ? 'nothing'
                : want
                ? 'PASS'
                : 'FAIL'}\n'
            '${result.tail}',
          );
        }
      }
      expect(unexpected, isEmpty, reason: unexpected.join('\n\n'));
    });
  });

  group('sessions', () {
    testWidgets('concurrent sessions keep their own logs and statistics', (
      tester,
    ) async {
      // The scheduler runs a session's demuxers, encoders and muxers on worker
      // threads, so its logs and statistics only reach it if its id follows
      // it onto them.
      const n = 3;
      final done = List.generate(n, (_) => Completer<FFmpegSession>());
      final statisticsIds = List.generate(n, (_) => <int>{});
      final sessions = <FFmpegSession>[];
      for (var i = 0; i < n; i++) {
        sessions.add(
          await FFmpegKit.executeWithArgumentsAsync(
            [
              '-hide_banner',
              '-f',
              'lavfi',
              '-i',
              'testsrc2=size=320x180:rate=30:duration=${3 + i}',
              '-f',
              'lavfi',
              '-i',
              'sine=frequency=${440 + 110 * i}:duration=${3 + i}',
              '-c:v',
              'mpeg4',
              '-c:a',
              'aac',
              '-y',
              '${paths.output}/conc_$i.mp4',
            ],
            done[i].complete,
            null,
            (statistics) => statisticsIds[i].add(statistics.getSessionId()),
          ),
        );
      }
      await Future.wait(
        done.map((c) => c.future),
      ).timeout(const Duration(minutes: 3));
      for (var i = 0; i < n; i++) {
        final s = sessions[i];
        final rc = (await s.getReturnCode())?.getValue();
        final logs = await s.getAllLogsAsString() ?? '';
        final others = [
          for (var j = 0; j < n; j++)
            if (j != i && logs.contains('conc_$j.mp4')) j,
        ];
        final ok =
            rc == 0 &&
            logs.contains('conc_$i.mp4') &&
            others.isEmpty &&
            statisticsIds[i].length == 1 &&
            statisticsIds[i].single == s.getSessionId();
        expectResult(
          'concurrent_$i',
          ok,
          'rc=$rc other sessions in log=$others '
              'statistics ids=${statisticsIds[i]}',
        );
      }
    });

    testWidgets('cancelling a running session ends it promptly', (
      tester,
    ) async {
      final done = Completer<FFmpegSession>();
      final watch = Stopwatch()..start();
      final running = await FFmpegKit.executeWithArgumentsAsync([
        '-hide_banner',
        '-re',
        '-f',
        'lavfi',
        '-i',
        'testsrc2=size=320x180:rate=30:duration=120',
        '-c:v',
        'mpeg4',
        '-f',
        'null',
        '-',
      ], done.complete);
      await Future<void>.delayed(const Duration(seconds: 2));
      await FFmpegKit.cancel(running.getSessionId());
      final cancelled = await done.future.timeout(const Duration(seconds: 30));
      final rc = await cancelled.getReturnCode();
      expectResult(
        'cancel_running',
        ReturnCode.isCancel(rc) && watch.elapsed.inSeconds < 15,
        'rc=$rc, ended ${watch.elapsedMilliseconds} ms after start',
      );
    });

    testWidgets('twenty sessions in a row leave no threads behind', (
      tester,
    ) async {
      final before = threadCount();
      var ok = 0;
      for (var i = 0; i < 20; i++) {
        final s = await FFmpegKit.executeWithArguments([
          '-hide_banner',
          '-f',
          'lavfi',
          '-i',
          'testsrc2=size=320x240:rate=25:duration=1',
          '-f',
          'lavfi',
          '-i',
          'sine=duration=1',
          '-c:v',
          'mpeg4',
          '-c:a',
          'aac',
          '-f',
          'null',
          '-',
        ]);
        if ((await s.getReturnCode())?.getValue() == 0) ok++;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      final after = threadCount();
      final grew = before == null || after == null ? 0 : after - before;
      expectResult(
        'sessions_20',
        ok == 20 && grew <= 4,
        'ok=$ok threads=${before ?? 'n/a'}->${after ?? 'n/a'}',
      );
    });
  });
}
