import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/level.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_native.dart';

// FFmpegKitConfig sets up once per isolate, and each test file runs in its
// own, so this file holds a single test that starts from no setup.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a call during setup waits for it, and a failed setup runs again',
      () async {
    final firstGetLogLevel = Completer<Object?>();
    var getLogLevelCalls = 0;
    var enableRedirectionCalls = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      const EventChannel('flutter.arthenica.com/ffmpeg_kit_event'),
      MockStreamHandler.inline(onListen: (_, __) {}),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.arthenica.com/ffmpeg_kit'),
      (call) async {
        switch (call.method) {
          case 'getLogLevel':
            getLogLevelCalls++;
            return getLogLevelCalls == 1
                ? firstGetLogLevel.future
                : Level.avLogInfo;
          case 'enableRedirection':
            enableRedirectionCalls++;
            return null;
          case 'getArch':
          case 'getPackageName':
          case 'getPlatform':
            return 'test';
          default:
            return null;
        }
      },
    );

    final first = FFmpegKitConfig.init();
    var secondDone = false;
    final second =
        FFmpegKitConfig.init().whenComplete(() => secondDone = true);
    await settle();
    expect(secondDone, isFalse);

    final firstFails = expectLater(first, throwsA('_getLogLevel failed.'));
    final secondFails = expectLater(second, throwsA('_getLogLevel failed.'));
    firstGetLogLevel.completeError(PlatformException(code: 'TEST'));
    await firstFails;
    await secondFails;
    expect(enableRedirectionCalls, 0);

    await FFmpegKitConfig.init();
    expect(getLogLevelCalls, 2);
    expect(enableRedirectionCalls, 1);
    expect(FFmpegKitConfig.getLogLevel(), Level.avLogInfo);
  });
}
