import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';
import 'package:ffmpeg_kit_flutter_new_platform_interface/method_channel_ffmpeg_kit_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Partial extends FFmpegKitPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> ffmpegKitConfigGetFFmpegVersion() async => 'n9.1';
}

class _Implements implements FFmpegKitPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelFFmpegKit();
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  test(
    'the default instance uses the method channel the native side registers',
    () {
      expect(FFmpegKitPlatform.instance, isA<MethodChannelFFmpegKit>());
      expect(platform.channel.name, 'flutter.arthenica.com/ffmpeg_kit');
    },
  );

  test('an instance must extend FFmpegKitPlatform', () {
    final before = FFmpegKitPlatform.instance;
    addTearDown(() => FFmpegKitPlatform.instance = before);

    expect(() => FFmpegKitPlatform.instance = _Implements(), throwsA(anything));
    final partial = _Partial();
    FFmpegKitPlatform.instance = partial;
    expect(FFmpegKitPlatform.instance, same(partial));
  });

  test(
    'a method an implementation leaves out throws UnimplementedError',
    () async {
      final partial = _Partial();
      expect(await partial.ffmpegKitConfigGetFFmpegVersion(), 'n9.1');
      expect(partial.ffmpegKitConfigGetPlatform, throwsUnimplementedError);
      expect(
        () => partial.ffmpegKitConfigReleaseSession(1),
        throwsUnimplementedError,
      );
    },
  );

  // The native code of every platform matches calls by these method names and
  // argument keys.
  final expected = <String, (Future<Object?> Function(), String, Object?)>{
    'abstractSessionCreateFFmpegSession': (
      () => platform.abstractSessionCreateFFmpegSession(['a', 'b c']),
      'ffmpegSession',
      {
        'arguments': ['a', 'b c'],
      },
    ),
    'abstractSessionCreateFFprobeSession': (
      () => platform.abstractSessionCreateFFprobeSession(['a', 'b c']),
      'ffprobeSession',
      {
        'arguments': ['a', 'b c'],
      },
    ),
    'abstractSessionCreateMediaInformationSession': (
      () => platform.abstractSessionCreateMediaInformationSession(['a', 'b c']),
      'mediaInformationSession',
      {
        'arguments': ['a', 'b c'],
      },
    ),
    'abstractSessionGetEndTime': (
      () => platform.abstractSessionGetEndTime(7),
      'abstractSessionGetEndTime',
      {'sessionId': 7},
    ),
    'abstractSessionGetDuration': (
      () => platform.abstractSessionGetDuration(7),
      'abstractSessionGetDuration',
      {'sessionId': 7},
    ),
    'abstractSessionGetAllLogs': (
      () => platform.abstractSessionGetAllLogs(7, 7),
      'abstractSessionGetAllLogs',
      {'sessionId': 7, 'waitTimeout': 7},
    ),
    'abstractSessionGetLogs': (
      () => platform.abstractSessionGetLogs(7),
      'abstractSessionGetLogs',
      {'sessionId': 7},
    ),
    'abstractSessionGetAllLogsAsString': (
      () => platform.abstractSessionGetAllLogsAsString(7, 7),
      'abstractSessionGetAllLogsAsString',
      {'sessionId': 7, 'waitTimeout': 7},
    ),
    'abstractSessionGetState': (
      () => platform.abstractSessionGetState(7),
      'abstractSessionGetState',
      {'sessionId': 7},
    ),
    'abstractSessionGetReturnCode': (
      () => platform.abstractSessionGetReturnCode(7),
      'abstractSessionGetReturnCode',
      {'sessionId': 7},
    ),
    'abstractSessionGetFailStackTrace': (
      () => platform.abstractSessionGetFailStackTrace(7),
      'abstractSessionGetFailStackTrace',
      {'sessionId': 7},
    ),
    'abstractSessionThereAreAsynchronousMessagesInTransmit': (
      () => platform.abstractSessionThereAreAsynchronousMessagesInTransmit(7),
      'abstractSessionThereAreAsynchronousMessagesInTransmit',
      {'sessionId': 7},
    ),
    'archDetectGetArch': (platform.archDetectGetArch, 'getArch', null),
    'ffmpegKitCancel': (platform.ffmpegKitCancel, 'cancel', null),
    'ffmpegKitCancelSession': (
      () => platform.ffmpegKitCancelSession(7),
      'cancelSession',
      {'sessionId': 7},
    ),
    'ffmpegKitListSessions': (
      platform.ffmpegKitListSessions,
      'getFFmpegSessions',
      null,
    ),
    'ffmpegKitConfigEnableRedirection': (
      platform.ffmpegKitConfigEnableRedirection,
      'enableRedirection',
      null,
    ),
    'ffmpegKitConfigDisableRedirection': (
      platform.ffmpegKitConfigDisableRedirection,
      'disableRedirection',
      null,
    ),
    'ffmpegKitConfigSetFontconfigConfigurationPath': (
      () => platform.ffmpegKitConfigSetFontconfigConfigurationPath('s'),
      'setFontconfigConfigurationPath',
      {'path': 's'},
    ),
    'ffmpegKitConfigSetFontDirectory': (
      () => platform.ffmpegKitConfigSetFontDirectory('s', {'k': 'v'}),
      'setFontDirectory',
      {
        'fontDirectory': 's',
        'fontNameMap': {'k': 'v'},
      },
    ),
    'ffmpegKitConfigSetFontDirectoryList': (
      () => platform.ffmpegKitConfigSetFontDirectoryList(
        ['a', 'b c'],
        {'k': 'v'},
      ),
      'setFontDirectoryList',
      {
        'fontDirectoryList': ['a', 'b c'],
        'fontNameMap': {'k': 'v'},
      },
    ),
    'ffmpegKitConfigRegisterNewFFmpegPipe': (
      platform.ffmpegKitConfigRegisterNewFFmpegPipe,
      'registerNewFFmpegPipe',
      null,
    ),
    'ffmpegKitConfigCloseFFmpegPipe': (
      () => platform.ffmpegKitConfigCloseFFmpegPipe('s'),
      'closeFFmpegPipe',
      {'ffmpegPipePath': 's'},
    ),
    'ffmpegKitConfigGetFFmpegVersion': (
      platform.ffmpegKitConfigGetFFmpegVersion,
      'getFFmpegVersion',
      null,
    ),
    'ffmpegKitConfigIsLTSBuild': (
      platform.ffmpegKitConfigIsLTSBuild,
      'isLTSBuild',
      null,
    ),
    'ffmpegKitConfigGetBuildDate': (
      platform.ffmpegKitConfigGetBuildDate,
      'getBuildDate',
      null,
    ),
    'ffmpegKitConfigSetEnvironmentVariable': (
      () => platform.ffmpegKitConfigSetEnvironmentVariable('s', 's'),
      'setEnvironmentVariable',
      {'variableName': 's', 'variableValue': 's'},
    ),
    'ffmpegKitConfigIgnoreSignal': (
      () => platform.ffmpegKitConfigIgnoreSignal(7),
      'ignoreSignal',
      {'signal': 7},
    ),
    'ffmpegKitConfigFFmpegExecute': (
      () => platform.ffmpegKitConfigFFmpegExecute(7),
      'ffmpegSessionExecute',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigFFprobeExecute': (
      () => platform.ffmpegKitConfigFFprobeExecute(7),
      'ffprobeSessionExecute',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigGetMediaInformationExecute': (
      () => platform.ffmpegKitConfigGetMediaInformationExecute(7, 7),
      'mediaInformationSessionExecute',
      {'sessionId': 7, 'waitTimeout': 7},
    ),
    'ffmpegKitConfigAsyncFFmpegExecute': (
      () => platform.ffmpegKitConfigAsyncFFmpegExecute(7),
      'asyncFFmpegSessionExecute',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigAsyncFFprobeExecute': (
      () => platform.ffmpegKitConfigAsyncFFprobeExecute(7),
      'asyncFFprobeSessionExecute',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigAsyncGetMediaInformationExecute': (
      () => platform.ffmpegKitConfigAsyncGetMediaInformationExecute(7, 7),
      'asyncMediaInformationSessionExecute',
      {'sessionId': 7, 'waitTimeout': 7},
    ),
    'ffmpegKitConfigSetLogLevel': (
      () => platform.ffmpegKitConfigSetLogLevel(7),
      'setLogLevel',
      {'level': 7},
    ),
    'ffmpegKitConfigGetSessionHistorySize': (
      platform.ffmpegKitConfigGetSessionHistorySize,
      'getSessionHistorySize',
      null,
    ),
    'ffmpegKitConfigSetSessionHistorySize': (
      () => platform.ffmpegKitConfigSetSessionHistorySize(7),
      'setSessionHistorySize',
      {'sessionHistorySize': 7},
    ),
    'ffmpegKitConfigGetSession': (
      () => platform.ffmpegKitConfigGetSession(7),
      'getSession',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigGetLastSession': (
      platform.ffmpegKitConfigGetLastSession,
      'getLastSession',
      null,
    ),
    'ffmpegKitConfigGetLastCompletedSession': (
      platform.ffmpegKitConfigGetLastCompletedSession,
      'getLastCompletedSession',
      null,
    ),
    'ffmpegKitConfigGetSessions': (
      platform.ffmpegKitConfigGetSessions,
      'getSessions',
      null,
    ),
    'clearSessions': (platform.clearSessions, 'clearSessions', null),
    'ffmpegKitConfigGetSessionsByState': (
      () => platform.ffmpegKitConfigGetSessionsByState(7),
      'getSessionsByState',
      {'state': 7},
    ),
    'ffmpegKitConfigMessagesInTransmit': (
      () => platform.ffmpegKitConfigMessagesInTransmit(7),
      'messagesInTransmit',
      {'sessionId': 7},
    ),
    'ffmpegKitConfigEnableLogs': (
      platform.ffmpegKitConfigEnableLogs,
      'enableLogs',
      null,
    ),
    'ffmpegKitConfigDisableLogs': (
      platform.ffmpegKitConfigDisableLogs,
      'disableLogs',
      null,
    ),
    'ffmpegKitConfigEnableStatistics': (
      platform.ffmpegKitConfigEnableStatistics,
      'enableStatistics',
      null,
    ),
    'ffmpegKitConfigDisableStatistics': (
      platform.ffmpegKitConfigDisableStatistics,
      'disableStatistics',
      null,
    ),
    'ffmpegKitConfigGetPlatform': (
      platform.ffmpegKitConfigGetPlatform,
      'getPlatform',
      null,
    ),
    'ffmpegKitConfigWriteToPipe': (
      () => platform.ffmpegKitConfigWriteToPipe('s', 's'),
      'writeToPipe',
      {'input': 's', 'pipe': 's'},
    ),
    'ffmpegKitConfigSelectDocumentForRead': (
      () => platform.ffmpegKitConfigSelectDocumentForRead('s', ['a', 'b c']),
      'selectDocument',
      {
        'writable': false,
        'type': 's',
        'extraTypes': ['a', 'b c'],
      },
    ),
    'ffmpegKitConfigSelectDocumentForWrite': (
      () => platform.ffmpegKitConfigSelectDocumentForWrite('s', 's', [
        'a',
        'b c',
      ]),
      'selectDocument',
      {
        'writable': true,
        'title': 's',
        'type': 's',
        'extraTypes': ['a', 'b c'],
      },
    ),
    'ffmpegKitConfigGetSafParameter': (
      () => platform.ffmpegKitConfigGetSafParameter('s', 's'),
      'getSafParameter',
      {'uri': 's', 'openMode': 's'},
    ),
    'ffmpegKitFlutterInitializerGetLogLevel': (
      platform.ffmpegKitFlutterInitializerGetLogLevel,
      'getLogLevel',
      null,
    ),
    'ffmpegSessionGetAllStatistics': (
      () => platform.ffmpegSessionGetAllStatistics(7, 7),
      'ffmpegSessionGetAllStatistics',
      {'sessionId': 7, 'waitTimeout': 7},
    ),
    'ffmpegSessionGetStatistics': (
      () => platform.ffmpegSessionGetStatistics(7),
      'ffmpegSessionGetStatistics',
      {'sessionId': 7},
    ),
    'ffprobeKitListFFprobeSessions': (
      platform.ffprobeKitListFFprobeSessions,
      'getFFprobeSessions',
      null,
    ),
    'ffprobeKitListMediaInformationSessions': (
      platform.ffprobeKitListMediaInformationSessions,
      'getMediaInformationSessions',
      null,
    ),
    'mediaInformationJsonParserFrom': (
      () => platform.mediaInformationJsonParserFrom('s'),
      'mediaInformationJsonParserFrom',
      {'ffprobeJsonOutput': 's'},
    ),
    'mediaInformationJsonParserFromWithError': (
      () => platform.mediaInformationJsonParserFromWithError('s'),
      'mediaInformationJsonParserFromWithError',
      {'ffprobeJsonOutput': 's'},
    ),
    'mediaInformationSessionGetMediaInformation': (
      () => platform.mediaInformationSessionGetMediaInformation(7),
      'getMediaInformation',
      {'sessionId': 7},
    ),
    'getPackageName': (platform.getPackageName, 'getPackageName', null),
    'getExternalLibraries': (
      platform.getExternalLibraries,
      'getExternalLibraries',
      null,
    ),
    'ffmpegKitConfigReleaseSession': (
      () => platform.ffmpegKitConfigReleaseSession(7),
      'releaseSession',
      {'sessionId': 7},
    ),
  };

  for (final MapEntry(key: name, value: (call, method, arguments))
      in expected.entries) {
    test('$name calls $method', () async {
      await call();
      expect(calls, hasLength(1));
      expect(calls.single.method, method);
      expect(calls.single.arguments, arguments);
    });
  }

  test(
    'a missing answer becomes false or an empty string where promised',
    () async {
      expect(
        await platform.abstractSessionThereAreAsynchronousMessagesInTransmit(7),
        isFalse,
      );
      expect(await platform.archDetectGetArch(), '');
    },
  );
}
