import 'dart:convert';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/level.dart';
import 'package:ffmpeg_kit_flutter_new_converter_gpl/log_redirection_strategy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// The package the example depends on; master is the full-gpl package.
const variant = 'converter-gpl';

const _inputs = [
  'audio.wav',
  'av1.mkv',
  'cp1252.srt',
  'h264.mp4',
  'hevc.mp4',
  'rotated_90.mp4',
  'src.nut',
  'subs.ass',
  'vp9.webm',
];

/// A check from checks/*.txt: `name|tool|arguments|expected text`. The
/// arguments use {in}, {out}, {fonts} and {font}; the expected text is a
/// regular expression searched for in the session's logs, followed by a
/// `BENCH rc=<return code>` line.
class Check {
  Check(String line) : parts = line.split('|');

  final List<String> parts;

  String get name => parts[0];
  String get tool => parts[1];
  String get arguments => parts[2];
  String get expected => parts.sublist(3).join('|');
}

class CheckResult {
  CheckResult(this.passed, this.returnCode, this.output);

  final bool passed;
  final int? returnCode;
  final String output;

  /// The last lines of output, for a failure message.
  String get tail {
    final lines = output.trim().split('\n');
    return lines.skip(lines.length > 12 ? lines.length - 12 : 0).join('\n');
  }
}

/// The folders the checks read and write, with the inputs copied out of the
/// app's assets.
class CheckPaths {
  CheckPaths._(this.root);

  final String root;

  String get input => '$root/in';
  String get output => '$root/out';
  String get fonts => '$root/fonts';
  String get font => '$fonts/Roboto-Regular.ttf';

  static Future<CheckPaths> prepare() async {
    final temp = await getTemporaryDirectory();
    final paths = CheckPaths._('${temp.path}/ffmpeg_kit_checks');
    final root = Directory(paths.root);
    if (root.existsSync()) root.deleteSync(recursive: true);
    for (final dir in [paths.input, paths.output, paths.fonts]) {
      Directory(dir).createSync(recursive: true);
    }
    for (final name in _inputs) {
      await _copyAsset('integration_test/media/$name', '${paths.input}/$name');
    }
    await _copyAsset('integration_test/fonts/Roboto-Regular.ttf', paths.font);
    // fill() uses paths relative to this folder: in a filter argument such as
    // subtitles=…:fontsdir=…, FFmpeg reads a Windows drive letter's colon as
    // an option separator.
    Directory.current = paths.root;
    await FFmpegKitConfig.setLogLevel(Level.avLogInfo);
    FFmpegKitConfig.setLogRedirectionStrategy(
      LogRedirectionStrategy.neverPrintLogs,
    );
    return paths;
  }

  String fill(String arguments) => arguments
      .replaceAll('{in}', 'in')
      .replaceAll('{out}', 'out')
      .replaceAll('{fonts}', 'fonts')
      .replaceAll('{font}', 'fonts/Roboto-Regular.ttf');
}

Future<void> _copyAsset(String asset, String path) async {
  final data = await rootBundle.load(asset);
  File(path).writeAsBytesSync(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
}

Future<List<Check>> loadChecks(String file) async =>
    _lines(
      await rootBundle.loadString('integration_test/checks/$file'),
    ).where((line) => line.trim().isNotEmpty).map(Check.new).toList();

/// This platform's expected result for each check (true for PASS), from
/// `expected/<variant>-<platform>.txt`; null when there is no such file yet.
Future<Map<String, bool>?> loadExpected() async {
  final String text;
  try {
    text = await rootBundle.loadString(
      'integration_test/expected/$variant-${Platform.operatingSystem}.txt',
    );
  } on FlutterError {
    return null;
  }
  return {
    for (final line in _lines(text))
      if (line.trim().isNotEmpty && !line.startsWith('#'))
        line.split(' ')[0]: line.split(' ')[1] == 'PASS',
  };
}

Future<CheckResult> runCheck(Check check, CheckPaths paths) async {
  final args =
      paths
          .fill(check.arguments)
          .split(' ')
          .where((s) => s.isNotEmpty)
          .toList();
  // An app has no stdout to read the md5 muxer's "-" from, so it writes a file.
  String? md5File;
  if (args.length > 2 && args.last == '-' && args[args.length - 2] == 'md5') {
    md5File = '${paths.output}/${check.name}.md5';
    args[args.length - 1] = md5File;
  }
  final session =
      check.tool == 'ffmpeg'
          ? await FFmpegKit.executeWithArguments(args)
          : await FFprobeKit.executeWithArguments(args);
  final rc = (await session.getReturnCode())?.getValue();
  var output = await session.getAllLogsAsString() ?? '';
  if (md5File != null && File(md5File).existsSync()) {
    output += '\n${File(md5File).readAsStringSync()}';
  }
  output += '\nBENCH rc=$rc';
  final passed = RegExp(check.expected, multiLine: true).hasMatch(output);
  return CheckResult(passed, rc, output);
}

/// The process's thread count on Android and Linux; null elsewhere.
int? threadCount() {
  final status = File('/proc/self/status');
  if (!status.existsSync()) return null;
  final match = RegExp(
    r'^Threads:\s+(\d+)',
    multiLine: true,
  ).firstMatch(status.readAsStringSync());
  return match == null ? null : int.parse(match.group(1)!);
}

/// The lines of an asset, whatever its line endings: a Windows checkout has
/// CRLF, and a trailing \r would end up in the check's expected text.
List<String> _lines(String text) => const LineSplitter().convert(text);
