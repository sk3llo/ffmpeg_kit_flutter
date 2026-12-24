# ffmpeg_kit_flutter_new_platform_interface

The platform interface of the [`ffmpeg_kit_flutter_new`](https://pub.dev/packages/ffmpeg_kit_flutter_new) packages: every call their Dart code makes to the native FFmpegKit libraries goes through `FFmpegKitPlatform`.

Apps don't depend on this package. They use one of the `ffmpeg_kit_flutter_new` packages, which bring it in.

## What is in it

- `FFmpegKitPlatform`: one method per native call, and `events`, the stream of logs, statistics and completions. Its members throw `UnimplementedError` until an implementation overrides them.
- `MethodChannelFFmpegKit`: the default implementation, on the method channel `flutter.arthenica.com/ffmpeg_kit` and the event channel `flutter.arthenica.com/ffmpeg_kit_event`, which the native side of every platform registers.
- `PlatformSession`, `PlatformLog`, `PlatformStatistics`: typed readers of the maps the native side returns.
- `FakeFFmpegKitPlatform`: a stand-in for the native side, for tests.

## Replacing the native side in a test

```dart
import 'package:ffmpeg_kit_flutter_new_platform_interface/fake_ffmpeg_kit_platform.dart';
import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';

void main() {
  final fake = FakeFFmpegKitPlatform()..completeOnExecute = false;
  FFmpegKitPlatform.instance = fake;

  // ... the code under test creates and starts session 1 ...

  fake.emitLog(1, 'frame=  10 fps=25\n');
  fake.emitStatistics(const PlatformStatistics(sessionId: 1, time: 400));
  fake.completeSession(1, returnCode: 0);

  print(fake.callsTo('abstractSessionCreateFFmpegSession'));
}
```

- With `completeOnExecute` left on, a session finishes as soon as it is executed, with `returnCodeOnExecute`.
- `fake.handlers['ffmpegKitConfigGetFFmpegVersion'] = (_) => 'n8.1';` replaces one method's answer.
- `fake.sessions[id]` holds a session's state, logs, statistics and media information.

## Events

`FFmpegKitPlatform.instance.events` delivers what the native side reports while sessions run:

```dart
FFmpegKitPlatform.instance.events.listen((event) {
  switch (event) {
    case FFmpegKitLogEvent(:final log):
      print('${log.sessionId}: ${log.message}');
    case FFmpegKitStatisticsEvent(:final statistics):
      print('${statistics.time} ms');
    case FFmpegKitCompleteEvent(:final sessionId):
      print('$sessionId finished');
  }
});
```

The native side keeps one listener for its event channel. The `ffmpeg_kit_flutter_new` packages up to 6.0.2 listen to it themselves, so an app that uses one of them must not listen to `events` too: the package would stop receiving its log, statistics and completion callbacks. The fake's `events` has no such limit.

## Origin

This package continues [`ffmpeg_kit_flutter_platform_interface`](https://pub.dev/packages/ffmpeg_kit_flutter_platform_interface) 0.2.1 by Taner Sener, which is no longer maintained. Both are under the MIT license.
