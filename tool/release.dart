// Points the nine packages at a new release, then regenerates the eight variant packages.
//
//   dart run tool/release.dart [--check] [--native <name>] [--maven <version>]
//       [--checksums <dir>] [--version <variant>=<version> ...] [--changelog <file>]
//
//   --native     the native release of the iOS, macOS, Linux and Windows bundles (9.1-beta.1):
//                the GitHub releases <name>-<variant>
//   --maven      the Android library's version on Maven Central (3.0.0-beta02)
//   --checksums  a folder with <variant>/checksums.json, the SwiftPM checksums of each variant's
//                XCFramework zips (build_spm_artifacts.sh writes them)
//   --version    a package's pub.dev version, once per package that changes
//   --changelog  an entry to put at the top of every package's CHANGELOG.md; {version}, {variant},
//                {package}, {maven} and {native} are filled in per package. A CHANGELOG that
//                already starts with that version is left alone.
//   --check      print what would change, and change nothing
//
// The native release, the Maven version and full-gpl's version and checksums are set in
// packages/ffmpeg_kit_flutter_new; the other packages' versions and checksums in
// tool/variants.yaml. Every template below must match, so a file that has drifted stops the run
// before anything is written.
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

const source = 'packages/ffmpeg_kit_flutter_new';

const nativeTemplates = {
  'scripts/setup_ios.sh': ['VERSION="{v}"'],
  'scripts/setup_macos.sh': ['VERSION="{v}"'],
  'scripts/build_spm_artifacts.sh': ['build_spm_artifacts.sh full-gpl {v}'],
  'ios/ffmpeg_kit_flutter_new.podspec': ["s.version          = '{v}'"],
  'macos/ffmpeg_kit_flutter_new.podspec': ["s.version          = '{v}'"],
  'ios/ffmpeg_kit_flutter_new/Package.swift': [
    '// FFmpeg {v} full-gpl prebuilt binaries.',
    'let ffmpegTag = "{v}-full-gpl"',
  ],
  'macos/ffmpeg_kit_flutter_new/Package.swift': [
    '// FFmpeg {v} full-gpl prebuilt binaries.',
    'let ffmpegTag = "{v}-full-gpl"',
  ],
  'linux/CMakeLists.txt': ['set(FFMPEGKIT_VERSION "{v}")'],
  'windows/CMakeLists.txt': ['set(FFMPEGKIT_VERSION "{v}")'],
  'README.md': [
    '[`{v}-full-gpl` release](https://github.com/sk3llo/ffmpeg_kit_flutter/releases/tag/{v}-full-gpl)',
  ],
};
const mavenTemplates = {
  'android/build.gradle': ['com.antonkarpenko:ffmpeg-kit-full-gpl:{v}"'],
};
const versionTemplates = {
  'pubspec.yaml': ['\nversion: {v}\n'],
  'README.md': ['  ffmpeg_kit_flutter_new: ^{v}\n'],
};
const swiftFiles = [
  'ios/ffmpeg_kit_flutter_new/Package.swift',
  'macos/ffmpeg_kit_flutter_new/Package.swift',
];

final files = <String, String>{};
final problems = <String>[];

String read(String path) => files[path] ??= File(path).readAsStringSync();

void replace(String path, String from, String to) {
  final text = read(path);
  if (!text.contains(from)) {
    problems.add('$path does not contain: ${from.trim()}');
    return;
  }
  files[path] = text.replaceAll(from, to);
}

void applyTemplates(
  Map<String, List<String>> templates,
  String from,
  String to,
) {
  if (from == to) return;
  for (final MapEntry(key: path, value: list) in templates.entries) {
    for (final t in list) {
      replace(
        '$source/$path',
        t.replaceAll('{v}', from),
        t.replaceAll('{v}', to),
      );
    }
  }
}

/// Sets [key] from [from] to [to] in [variant]'s block of variants.yaml; a missing key or value is a problem.
void setVariantValue(String variant, String key, String from, String to) {
  const path = 'tool/variants.yaml';
  final text = read(path);
  final block = RegExp(
    '^  ${RegExp.escape(variant)}:\n(?:    .*\n|      .*\n|\n)*',
    multiLine: true,
  ).firstMatch(text);
  if (block == null) {
    problems.add('$path has no variant $variant');
    return;
  }
  final line = RegExp(
    '^( +${RegExp.escape(key)}: )${RegExp.escape(from)}\$',
    multiLine: true,
  );
  final body = block[0]!;
  if (!line.hasMatch(body)) {
    problems.add('$path: $variant has no "$key: $from"');
    return;
  }
  files[path] = text.replaceRange(
    block.start,
    block.end,
    body.replaceFirstMapped(line, (m) => '${m[1]}$to'),
  );
}

String option(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i < 0) return '';
  if (i + 1 >= args.length) usage('$name needs a value');
  return args[i + 1];
}

Never usage(String message) {
  stderr.writeln(
    '$message\n\nusage: dart run tool/release.dart [--check] [--native <name>] '
    '[--maven <version>] [--checksums <dir>] [--version <variant>=<version> ...] '
    '[--changelog <file>]',
  );
  exit(2);
}

void main(List<String> args) {
  Directory.current = File.fromUri(Platform.script).parent.parent.path;
  final check = args.contains('--check');
  final yaml =
      loadYaml(File('tool/variants.yaml').readAsStringSync()) as YamlMap;
  final variants = (yaml['variants'] as YamlMap).cast<String, YamlMap>();
  final sourceVariant = yaml['source'] as String;

  final native = RegExp(
    r'^VERSION="(.*)"$',
    multiLine: true,
  ).firstMatch(read('$source/scripts/setup_ios.sh'))![1]!;
  final maven = RegExp(
    r'ffmpeg-kit-full-gpl:([^"]+)"',
  ).firstMatch(read('$source/android/build.gradle'))![1]!;
  final newNative = option(args, '--native').ifEmpty(native);
  final newMaven = option(args, '--maven').ifEmpty(maven);
  applyTemplates(nativeTemplates, native, newNative);
  applyTemplates(mavenTemplates, maven, newMaven);

  final versions = {
    for (final e in variants.entries) e.key: e.value['version'] as String,
  };
  for (var i = 0; i < args.length; i++) {
    if (args[i] != '--version') continue;
    if (i + 1 >= args.length || !args[i + 1].contains('='))
      usage('--version needs <variant>=<version>');
    final [variant, version] = args[i + 1].split('=');
    if (!variants.containsKey(variant))
      usage('no variant $variant in tool/variants.yaml');
    if (version == versions[variant]) continue;
    setVariantValue(variant, 'version', versions[variant]!, version);
    if (variant == sourceVariant)
      applyTemplates(versionTemplates, versions[variant]!, version);
    versions[variant] = version;
  }

  final checksumsDir = option(args, '--checksums');
  if (checksumsDir.isNotEmpty) {
    for (final MapEntry(key: variant, value: v) in variants.entries) {
      final json = File('$checksumsDir/$variant/checksums.json');
      if (!json.existsSync()) {
        problems.add('no ${json.path}');
        continue;
      }
      final want = (jsonDecode(json.readAsStringSync()) as Map)
          .cast<String, String>();
      final have = (v['checksums'] as YamlMap).cast<String, String>();
      if (want.keys.toSet().difference(have.keys.toSet()).isNotEmpty ||
          have.keys.toSet().difference(want.keys.toSet()).isNotEmpty) {
        problems.add(
          '${json.path} names ${want.keys.toList()}, variants.yaml ${have.keys.toList()}',
        );
        continue;
      }
      for (final MapEntry(key: lib, value: sum) in want.entries) {
        if (sum == have[lib]) continue;
        setVariantValue(variant, lib, have[lib]!, sum);
        if (variant == sourceVariant) {
          for (final f in swiftFiles) {
            replace(
              '$source/$f',
              '("$lib", "${have[lib]}")',
              '("$lib", "$sum")',
            );
          }
        }
      }
    }
  }

  final changelog = option(args, '--changelog');
  if (changelog.isNotEmpty) {
    final entry = File(changelog).readAsStringSync().trimRight();
    for (final MapEntry(key: variant, value: v) in variants.entries) {
      final package = v['package'] as String;
      final path = 'packages/$package/CHANGELOG.md';
      final text = read(path);
      final version = versions[variant]!;
      if (text.startsWith('## $version\n')) continue;
      final filled = entry
          .replaceAll('{version}', version)
          .replaceAll('{variant}', variant)
          .replaceAll('{package}', package)
          .replaceAll('{maven}', newMaven)
          .replaceAll('{native}', newNative);
      if (!filled.startsWith('## $version\n')) {
        problems.add('$changelog must start with "## {version}"');
        break;
      }
      files[path] = '$filled\n\n$text';
    }
  }

  if (problems.isNotEmpty) {
    stderr.writeln(
      'Nothing written:\n${problems.map((p) => '  $p').join('\n')}',
    );
    exit(1);
  }
  final changed = [
    for (final MapEntry(key: path, value: text) in files.entries)
      if (text != File(path).readAsStringSync()) path,
  ]..sort();
  stdout.writeln('native $native -> $newNative, Maven $maven -> $newMaven');
  for (final variant in variants.keys) {
    stdout.writeln('  $variant ${versions[variant]}');
  }
  stdout.writeln(
    '${check ? 'would change' : 'changed'} ${changed.length} files'
    '${changed.isEmpty ? '' : ':\n  ${changed.join('\n  ')}'}',
  );
  if (check) return;
  for (final path in changed) {
    File(path).writeAsStringSync(files[path]!);
  }
  final generate = Process.runSync(Platform.resolvedExecutable, [
    'run',
    'tool/generate.dart',
  ]);
  stdout.write(generate.stdout);
  stderr.write(generate.stderr);
  exit(generate.exitCode);
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
