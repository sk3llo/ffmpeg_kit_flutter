# FFmpegKit for Flutter

Run FFmpeg and FFprobe commands from Dart on Android, iOS, macOS, Windows and Linux. The plugin is
published as nine packages that share the same Dart API and differ only in the native libraries
they bundle; [the main package's README](packages/ffmpeg_kit_flutter_new/README.md) explains how
to choose one and how to use it.

| Package | Folder |
|---|---|
| [`ffmpeg_kit_flutter_new_min`](https://pub.dev/packages/ffmpeg_kit_flutter_new_min) | [packages/ffmpeg_kit_flutter_new_min](packages/ffmpeg_kit_flutter_new_min) |
| [`ffmpeg_kit_flutter_new_min_gpl`](https://pub.dev/packages/ffmpeg_kit_flutter_new_min_gpl) | [packages/ffmpeg_kit_flutter_new_min_gpl](packages/ffmpeg_kit_flutter_new_min_gpl) |
| [`ffmpeg_kit_flutter_new_https`](https://pub.dev/packages/ffmpeg_kit_flutter_new_https) | [packages/ffmpeg_kit_flutter_new_https](packages/ffmpeg_kit_flutter_new_https) |
| [`ffmpeg_kit_flutter_new_https_gpl`](https://pub.dev/packages/ffmpeg_kit_flutter_new_https_gpl) | [packages/ffmpeg_kit_flutter_new_https_gpl](packages/ffmpeg_kit_flutter_new_https_gpl) |
| [`ffmpeg_kit_flutter_new_audio`](https://pub.dev/packages/ffmpeg_kit_flutter_new_audio) | [packages/ffmpeg_kit_flutter_new_audio](packages/ffmpeg_kit_flutter_new_audio) |
| [`ffmpeg_kit_flutter_new_video`](https://pub.dev/packages/ffmpeg_kit_flutter_new_video) | [packages/ffmpeg_kit_flutter_new_video](packages/ffmpeg_kit_flutter_new_video) |
| [`ffmpeg_kit_flutter_new_converter_gpl`](https://pub.dev/packages/ffmpeg_kit_flutter_new_converter_gpl) | [packages/ffmpeg_kit_flutter_new_converter_gpl](packages/ffmpeg_kit_flutter_new_converter_gpl) |
| [`ffmpeg_kit_flutter_new_full`](https://pub.dev/packages/ffmpeg_kit_flutter_new_full) | [packages/ffmpeg_kit_flutter_new_full](packages/ffmpeg_kit_flutter_new_full) |
| [`ffmpeg_kit_flutter_new`](https://pub.dev/packages/ffmpeg_kit_flutter_new) (full-gpl) | [packages/ffmpeg_kit_flutter_new](packages/ffmpeg_kit_flutter_new) |

## Depending on a package through git

Use the package's folder on `master`:

```yaml
dependencies:
  ffmpeg_kit_flutter_new_min:
    git:
      url: https://github.com/sk3llo/ffmpeg_kit_flutter
      path: packages/ffmpeg_kit_flutter_new_min
```

The branches each package used to live on (`min`, `https-gpl`, …) are no longer updated.
`release-8.1/<branch>` still carries the 8.1 line.

## Changing the plugin

Edit `packages/ffmpeg_kit_flutter_new`, the full-gpl package. The other eight are generated from it
and `tool/variants.yaml`, which holds what differs between them (name, version, description,
SwiftPM checksums and so on); only their `CHANGELOG.md` is edited by hand. After a change, run:

```bash
dart pub get --directory=tool
dart run tool/generate.dart
```

CI runs `dart run tool/generate.dart --check`, which fails when a generated package is out of date.

## Releasing

`tool/release.dart` sets what a release changes: the native release the iOS, macOS, Linux and
Windows bundles come from, the Android library's Maven version, the SwiftPM checksums, each
package's version and a CHANGELOG entry. For example, for a 9.1 release:

```bash
dart run tool/release.dart --check --native 9.1 --maven 3.0.0 --checksums <spm dir> \
  --version full-gpl=6.0.0 --version min=5.0.0 --changelog <entry.md>
```

Without `--check` it writes the files and regenerates the eight packages. Each package is then
published from its folder with `flutter pub publish`.
