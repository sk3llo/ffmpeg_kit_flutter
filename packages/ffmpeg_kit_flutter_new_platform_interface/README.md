# ffmpeg_kit_flutter_new_platform_interface

The platform interface of the [`ffmpeg_kit_flutter_new`](https://pub.dev/packages/ffmpeg_kit_flutter_new) packages: every call their Dart code makes to the native FFmpegKit libraries goes through `FFmpegKitPlatform`.

Apps don't depend on this package. They use one of the `ffmpeg_kit_flutter_new` packages, which bring it in.

## What is in it

- `FFmpegKitPlatform`: one method per native call. Its methods throw `UnimplementedError` until an implementation overrides them.
- `MethodChannelFFmpegKit`: the default implementation, on the method channel `flutter.arthenica.com/ffmpeg_kit`, which the native side of every platform registers.

## Replacing the native side in a test

```dart
import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakeFFmpegKit extends FFmpegKitPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> ffmpegKitConfigGetFFmpegVersion() async => 'n9.1';
}

void main() {
  FFmpegKitPlatform.instance = FakeFFmpegKit();
}
```

Logs, statistics and completion events arrive on an event channel that the packages listen to themselves; this interface doesn't cover it.

## Origin

This package continues [`ffmpeg_kit_flutter_platform_interface`](https://pub.dev/packages/ffmpeg_kit_flutter_platform_interface) 0.2.1 by Taner Sener, which is no longer maintained. Both are under the MIT license.
