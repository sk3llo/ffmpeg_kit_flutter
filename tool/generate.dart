// Generates packages/ffmpeg_kit_flutter_new_<variant> for the eight variants from
// packages/ffmpeg_kit_flutter_new (full-gpl) and tool/variants.yaml.
//
//   dart pub get --directory=tool         once
//   dart run tool/generate.dart           regenerate the eight packages
//   dart run tool/generate.dart --check   fail if any of them differs from what it would generate
//
// A generated package is the full-gpl package with its name replaced, and the values that belong
// to a variant replaced by the rules below. Its CHANGELOG.md is its own and never touched.
// LICENSE.GPLv3 is left out of the packages without GPL components.
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

const source = 'ffmpeg_kit_flutter_new';
const kept = {'CHANGELOG.md'};

/// The source package's name, wherever it isn't another package's name: the README links to
/// every package, and those links must stay as they are.
late final RegExp packageName;

/// Text that depends on the variant: file (in the source package) -> templates. Each template is
/// filled with full-gpl's values, with the package name replaced, to find the text, and with the
/// variant's values to replace it. A template that no longer matches stops the generator.
const rules = {
  'pubspec.yaml': ['description: {description}\n', '\nversion: {version}\n'],
  'android/build.gradle': ['com.antonkarpenko:ffmpeg-kit-{variant}:'],
  'ios/$source.podspec': ["'{variant}'"],
  'macos/$source.podspec': ["'{variant}'"],
  'ios/$source/Package.swift': [
    ' {variant} prebuilt binaries.',
    '-{variant}"\n',
    '{checksums}',
    '.library(name: "{product}"',
  ],
  'macos/$source/Package.swift': [
    ' {variant} prebuilt binaries.',
    '-{variant}"\n',
    '{checksums}',
    '.library(name: "{product}"',
  ],
  'linux/CMakeLists.txt': ['set(FFMPEGKIT_PACKAGE "{variant}")'],
  'windows/CMakeLists.txt': ['set(FFMPEGKIT_PACKAGE "{variant}")'],
  'scripts/setup_ios.sh': ['VARIANT="{variant}"'],
  'scripts/setup_macos.sh': ['VARIANT="{variant}"'],
  'example/integration_test/support/checks.dart': [
    "const variant = '{variant}';",
  ],
  'README.md': [
    '# FFmpegKit for Flutter: {title}\n',
    'license-{license_badge}-blue',
    '`{package}` is the **{title}** variant: {blurb}. See',
    '{videotoolbox_feature}',
    '  {package}: ^{version}\n',
    'Version {migration_version} moves',
    '{package_table}',
    '-{variant}` release]',
    '-{variant}) the first time',
    'The plugin is licensed under LGPL 3.0. {license_note}\n',
  ],
};

late final Map<String, Map<String, String>> variants;

void main(List<String> args) {
  final check = args.contains('--check');
  final root = File.fromUri(Platform.script).parent.parent.path;
  Directory.current = root;
  final yaml =
      loadYaml(File('tool/variants.yaml').readAsStringSync()) as YamlMap;
  final all = (yaml['variants'] as YamlMap).cast<String, YamlMap>();
  variants = {for (final e in all.entries) e.key: values(e.key, e.value, all)};
  final others = [
    for (final v in all.values)
      if (v['package'] != source)
        (v['package'] as String).substring(source.length),
  ]..sort((a, b) => b.length.compareTo(a.length));
  packageName = RegExp('$source(?!(?:${others.join('|')})(?![A-Za-z0-9_]))');
  final sourceVariant = yaml['source'] as String;

  final files = listFiles('packages/$source');
  var differing = 0;
  for (final variant in variants.keys.where((v) => v != sourceVariant)) {
    final values = variants[variant]!;
    final package = values['package']!;
    final want = generate(files, variants[sourceVariant]!, values);
    final have = listFiles('packages/$package')
      ..removeWhere((path, _) => kept.contains(path));
    final changed = [
      for (final path in {...want.keys, ...have.keys})
        if (!sameFile(want[path], have[path])) path,
    ]..sort();
    if (check) {
      for (final path in changed) {
        stderr.writeln(
          'packages/$package/$path ${have.containsKey(path)
              ? want.containsKey(path)
                    ? 'differs'
                    : 'should not exist'
              : 'is missing'}',
        );
      }
      differing += changed.length;
      continue;
    }
    for (final path in changed) {
      final file = File('packages/$package/$path');
      final content = want[path];
      if (content == null) {
        file.deleteSync();
        continue;
      }
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(content.bytes);
      if (content.executable) Process.runSync('chmod', ['+x', file.path]);
    }
    stdout.writeln(
      'packages/$package: ${changed.length} files written or removed',
    );
  }
  if (check && differing > 0) {
    stderr.writeln(
      '\n$differing files differ from what tool/generate.dart makes. Run:\n'
      '  dart run tool/generate.dart',
    );
    exit(1);
  }
}

class Content {
  Content(this.bytes, this.executable);

  final List<int> bytes;
  final bool executable;
}

bool sameFile(Content? a, Content? b) {
  if (a == null || b == null) return a == b;
  if (a.executable != b.executable || a.bytes.length != b.bytes.length)
    return false;
  for (var i = 0; i < a.bytes.length; i++) {
    if (a.bytes[i] != b.bytes[i]) return false;
  }
  return true;
}

/// The package's files as git sees them: tracked, or new and not ignored.
Map<String, Content> listFiles(String dir) {
  if (!Directory(dir).existsSync()) return {};
  final result = Process.runSync('git', [
    'ls-files',
    '-z',
    '--cached',
    '--others',
    '--exclude-standard',
    '--',
    dir,
  ]);
  if (result.exitCode != 0)
    throw StateError('git ls-files failed: ${result.stderr}');
  final paths = (result.stdout as String)
      .split('\x00')
      .where((p) => p.isNotEmpty);
  return {
    for (final path in paths)
      if (File(path).existsSync())
        path.substring(dir.length + 1): Content(
          File(path).readAsBytesSync(),
          File(path).statSync().mode & 0x49 != 0,
        ),
  };
}

Map<String, Content> generate(
  Map<String, Content> files,
  Map<String, String> from,
  Map<String, String> to,
) {
  final package = to['package']!;
  final out = <String, Content>{};
  for (final MapEntry(key: path, value: content) in files.entries) {
    if (kept.contains(path)) continue;
    if (path == 'LICENSE.GPLv3' && to['gpl'] != 'true') continue;
    final outPath = path.replaceAll(packageName, package);
    final String text;
    try {
      text = utf8.decode(content.bytes);
    } on FormatException {
      out[outPath] = content;
      continue;
    }
    var result = text.replaceAll(packageName, package);
    for (final template in rules[path] ?? const <String>[]) {
      final find = fill(template, from).replaceAll(packageName, package);
      if (!result.contains(find)) {
        throw StateError(
          'packages/$source/$path no longer contains the text for the rule '
          '"$template" in tool/generate.dart:\n$find',
        );
      }
      result = result.replaceAll(find, fill(template, to));
    }
    out[outPath] = Content(utf8.encode(result), content.executable);
  }
  return out;
}

String fill(String template, Map<String, String> values) =>
    template.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final value = values[m[1]];
      if (value == null) throw StateError('no value for {${m[1]}}');
      return value;
    });

Map<String, String> values(
  String variant,
  YamlMap v,
  Map<String, YamlMap> all,
) {
  final package = v['package'] as String;
  final gplComponents = v['gpl_components'] as String?;
  final checksums = (v['checksums'] as YamlMap).cast<String, String>();
  return {
    'variant': variant,
    'package': package,
    'product': package.replaceAll('_', '-'),
    'title': v['title'] as String,
    'description': v['description'] as String,
    'blurb': v['blurb'] as String,
    'version': v['version'] as String,
    'migration_version': v['migration_version'] as String,
    'gpl': '${gplComponents != null}',
    'license_badge': gplComponents != null ? 'GPL--3.0' : 'LGPL--3.0',
    'license_note': gplComponents != null
        ? 'This package also includes GPL 3.0 components ($gplComponents), so an application '
              'that uses it is distributed under GPL 3.0.'
        : 'This package contains no GPL components. If you need `x264`, `x265`, `xvidcore` or '
              '`vid.stab`, use the matching `-gpl` package.',
    'videotoolbox_feature': v['videotoolbox'] == true
        ? '- Hardware-accelerated encoding and decoding through VideoToolbox on iOS and macOS.\n'
        : '',
    'checksums': [
      for (final e in checksums.entries) '    ("${e.key}", "${e.value}"),\n',
    ].join(),
    'package_table': [
      for (final MapEntry(key: name, value: other) in all.entries)
        '| [`${other['package'] == source ? source : (other['package'] as String).substring(source.length)}`]'
            '(https://pub.dev/packages/${other['package']})'
            '${name == variant ? ' (this package)' : ''} | ${other['summary']} |\n',
    ].join(),
  };
}
