## 1.1.0

* **`FFmpegKitPlatform.events`**: the logs, statistics and completions of every session as a typed stream (`FFmpegKitLogEvent`, `FFmpegKitStatisticsEvent`, `FFmpegKitCompleteEvent`). `MethodChannelFFmpegKit` reads them from the event channel `flutter.arthenica.com/ffmpeg_kit_event`. The `ffmpeg_kit_flutter_new` packages up to 6.0.2 still listen to that channel themselves; an app that uses one of them must not listen to `events` as well, or the package stops receiving its callbacks.
* **`PlatformSession`, `PlatformLog` and `PlatformStatistics`** read the maps the native side returns for sessions, log lines and progress reports, and write them back.
* **`FakeFFmpegKitPlatform`** (`fake_ffmpeg_kit_platform.dart`): a platform for tests that keeps sessions in memory, records every call, and lets a test emit logs and statistics and finish a session.
* No existing member changes.

## 1.0.1

* Documents every method of `FFmpegKitPlatform` and adds an example.
* Formats the code with `dart format`. No behaviour change.

## 1.0.0

* First release, for the `ffmpeg_kit_flutter_new` packages. It continues `ffmpeg_kit_flutter_platform_interface` 0.2.1, which is no longer maintained: the same `FFmpegKitPlatform` and `MethodChannelFFmpegKit` classes, methods and channel name.
* Adds `ffmpegKitConfigReleaseSession`, which the packages called on the method channel directly.
* Needs Dart 3.11 and Flutter 3.41, as the packages do.
