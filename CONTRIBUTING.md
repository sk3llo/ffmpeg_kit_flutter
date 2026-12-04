# Contributing

## Where the code is

The plugin is published as nine packages, each in `packages/<name>`. Only
`packages/ffmpeg_kit_flutter_new`, the full-gpl package, is edited by hand. The other eight, and
the repository's `README.md`, are generated from it and `tool/variants.yaml`, which holds what
differs between the packages (name, version, description, SwiftPM checksums and so on). Each
package's `CHANGELOG.md` is the exception: it is edited by hand in every package.

## Changing the plugin

Edit `packages/ffmpeg_kit_flutter_new`, then regenerate:

```bash
dart pub get --directory=tool
dart run tool/generate.dart
```

Commit the regenerated files with your change. CI runs `dart run tool/generate.dart --check`,
which fails when a generated file is out of date.

## Tests

From a package's folder:

```bash
flutter test
cd example
flutter test integration_test/checks_test.dart integration_test/ffmpeg_kit_test.dart integration_test/font_directory_test.dart -d <device>
```

`checks_test.dart` runs the codec, filter, protocol and container checks and compares each result
with `example/integration_test/expected/<variant>-<platform>.txt`, so a library that appears or
disappears fails it.

On Windows, a deep checkout can make the example fail to link with `LNK1104: cannot open file
…_plugin.dll`: the linker's intermediate files pass Windows' 260-character path limit.
converter-gpl, with the longest package name, hits it first. Copy the package, without
`example/build`, to a short folder, as CI does with `C:\p`, and build the example there.

Pull requests build and run full-gpl and min on every platform. All nine packages run nightly, and
on request from the Actions tab (`workflow_dispatch`, `all_packages`).

## Releasing

`tool/release.dart` sets what a release changes: the native release the iOS, macOS, Linux and
Windows bundles come from, the SHA-256 of the archives the packages download from it, the Android
library's Maven version, the SwiftPM checksums, each package's version and a CHANGELOG entry. For
example, for a 9.1 release:

```bash
dart run tool/release.dart --check --native 9.1 --digests --maven 3.0.0 --checksums <spm dir> \
  --version full-gpl=6.0.0 --version min=5.0.0 --changelog <entry.md>
```

`--digests` reads each archive's SHA-256 from its GitHub release, so upload the native release's
assets first. The packages refuse a download with another SHA-256, so a replaced asset fails the
build rather than reaching an app. Before publishing, `dart run tool/release.dart --check --digests`
should report no file to change. CI runs it too: `--check` exits 1 when a file would change.

Without `--check` it writes the files and regenerates the eight packages and `README.md`. Each
package is then published from its folder with `flutter pub publish`.
