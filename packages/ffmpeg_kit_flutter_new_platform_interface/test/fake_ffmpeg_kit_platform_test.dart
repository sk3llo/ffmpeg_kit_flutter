import 'package:ffmpeg_kit_flutter_new_platform_interface/fake_ffmpeg_kit_platform.dart';
import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFFmpegKitPlatform fake;
  late List<FFmpegKitEvent> events;

  setUp(() {
    fake = FakeFFmpegKitPlatform();
    events = [];
    fake.events.listen(events.add);
  });

  Future<int> create(List<String> arguments) async {
    final map = await fake.abstractSessionCreateFFmpegSession(arguments);
    return PlatformSession.fromMap(map!).sessionId;
  }

  test('can be set as the platform instance', () {
    final before = FFmpegKitPlatform.instance;
    addTearDown(() => FFmpegKitPlatform.instance = before);
    FFmpegKitPlatform.instance = fake;
    expect(FFmpegKitPlatform.instance, same(fake));
  });

  test('a created session has its own id, type and arguments', () async {
    final first = PlatformSession.fromMap(
      (await fake.abstractSessionCreateFFmpegSession(['-i', 'a b.mp4']))!,
    );
    final second = PlatformSession.fromMap(
      (await fake.abstractSessionCreateFFprobeSession(['-version']))!,
    );
    final third = PlatformSession.fromMap(
      (await fake.abstractSessionCreateMediaInformationSession(['x']))!,
    );
    expect([first.sessionId, second.sessionId, third.sessionId], [1, 2, 3]);
    expect(first.type, PlatformSessionType.ffmpeg);
    expect(second.type, PlatformSessionType.ffprobe);
    expect(third.type, PlatformSessionType.mediaInformation);
    expect(first.arguments, ['-i', 'a b.mp4']);
    expect(first.command, '-i a b.mp4');
    expect(await fake.abstractSessionGetState(1), 0);
    expect(await fake.abstractSessionGetReturnCode(1), isNull);
  });

  test(
    'an asynchronous execute returns before the session completes',
    () async {
      final id = await create(['-i', 'in.mp4', 'out.mp4']);
      final execute = fake.ffmpegKitConfigAsyncFFmpegExecute(id);
      expect(events, isEmpty);
      await execute;
      await pumpEventQueue();

      expect(events.single, isA<FFmpegKitCompleteEvent>());
      final complete = events.single as FFmpegKitCompleteEvent;
      expect(complete.sessionId, id);
      expect(complete.session?.startTime, isNotNull);
      expect(await fake.abstractSessionGetState(id), 3);
      expect(await fake.abstractSessionGetReturnCode(id), 0);
      expect(await fake.abstractSessionGetEndTime(id), isNotNull);
    },
  );

  test('a blocking execute has completed when it returns', () async {
    fake.returnCodeOnExecute = 1;
    final id = await create(['-bad']);
    await fake.ffmpegKitConfigFFmpegExecute(id);
    expect(events.single, isA<FFmpegKitCompleteEvent>());
    expect(await fake.abstractSessionGetReturnCode(id), 1);
  });

  test(
    'with completeOnExecute off a session runs until it is completed',
    () async {
      fake.completeOnExecute = false;
      final id = await create(['-i', 'in.mp4', 'out.mp4']);
      await fake.ffmpegKitConfigAsyncFFmpegExecute(id);
      await pumpEventQueue();
      expect(events, isEmpty);
      expect(await fake.abstractSessionGetState(id), 1);

      fake.emitLog(id, 'frame=1\n');
      fake.emitLog(id, 'failed\n', level: 16);
      fake.emitStatistics(PlatformStatistics(sessionId: id, time: 500));
      fake.completeSession(id, returnCode: 2);

      expect(events.map((e) => e.runtimeType), [
        FFmpegKitLogEvent,
        FFmpegKitLogEvent,
        FFmpegKitStatisticsEvent,
        FFmpegKitCompleteEvent,
      ]);
      expect((events[1] as FFmpegKitLogEvent).log.level, 16);
      expect(
        await fake.abstractSessionGetAllLogsAsString(id, null),
        'frame=1\nfailed\n',
      );
      expect(
        PlatformLog.fromMap(
          (await fake.abstractSessionGetLogs(id))!.first as Map,
        ).message,
        'frame=1\n',
      );
      expect(
        PlatformStatistics.fromMap(
          (await fake.ffmpegSessionGetStatistics(id))!.single as Map,
        ).time,
        500,
      );
      expect(await fake.abstractSessionGetState(id), 3);
      expect(await fake.abstractSessionGetReturnCode(id), 2);
    },
  );

  test('a session completed with a stack trace has failed', () async {
    fake.completeOnExecute = false;
    final id = await create(['x']);
    await fake.ffmpegKitConfigAsyncFFmpegExecute(id);
    fake.completeSession(id, failStackTrace: 'boom');
    expect(await fake.abstractSessionGetState(id), 2);
    expect(await fake.abstractSessionGetReturnCode(id), isNull);
    expect(await fake.abstractSessionGetFailStackTrace(id), 'boom');
  });

  test('cancel finishes running sessions with 255 and leaves others', () async {
    fake.completeOnExecute = false;
    final running = await create(['a']);
    final other = await create(['b']);
    final created = await create(['c']);
    await fake.ffmpegKitConfigAsyncFFmpegExecute(running);
    await fake.ffmpegKitConfigAsyncFFmpegExecute(other);

    await fake.ffmpegKitCancelSession(running);
    expect(await fake.abstractSessionGetReturnCode(running), 255);
    expect(await fake.abstractSessionGetState(other), 1);

    await fake.ffmpegKitCancel();
    expect(await fake.abstractSessionGetReturnCode(other), 255);
    expect(await fake.abstractSessionGetState(created), 0);
    expect(events, hasLength(2));
  });

  test('sessions are listed by type and state, released and cleared', () async {
    final ffmpeg = await create(['a']);
    await fake.abstractSessionCreateFFprobeSession(['b']);
    await fake.abstractSessionCreateMediaInformationSession(['c']);
    await fake.ffmpegKitConfigFFmpegExecute(ffmpeg);

    int idOf(Object? map) => PlatformSession.fromMap(map! as Map).sessionId;
    expect((await fake.ffmpegKitListSessions())!.map(idOf), [1]);
    expect((await fake.ffprobeKitListFFprobeSessions())!.map(idOf), [2]);
    expect((await fake.ffprobeKitListMediaInformationSessions())!.map(idOf), [
      3,
    ]);
    expect((await fake.ffmpegKitConfigGetSessions())!.map(idOf), [1, 2, 3]);
    expect((await fake.ffmpegKitConfigGetSessionsByState(3))!.map(idOf), [1]);
    expect(idOf(await fake.ffmpegKitConfigGetLastSession()), 3);
    expect(idOf(await fake.ffmpegKitConfigGetSession(2)), 2);

    await fake.ffmpegKitConfigReleaseSession(2);
    expect(await fake.ffmpegKitConfigGetSession(2), isNull);
    await fake.clearSessions();
    expect(await fake.ffmpegKitConfigGetSessions(), isEmpty);
    expect(await fake.ffmpegKitConfigGetLastSession(), isNull);
  });

  test('a media information session answers what the test gave it', () async {
    final map = await fake.abstractSessionCreateMediaInformationSession(['x']);
    final id = PlatformSession.fromMap(map!).sessionId;
    fake.sessions[id]!.mediaInformation = {'format': 'mov'};
    expect(await fake.mediaInformationSessionGetMediaInformation(id), {
      'format': 'mov',
    });
    expect(await fake.mediaInformationJsonParserFrom('{"a": 1}'), {'a': 1});
    expect(await fake.mediaInformationJsonParserFrom('not json'), isNull);
    expect(
      () => fake.mediaInformationJsonParserFromWithError('not json'),
      throwsFormatException,
    );
  });

  test('settings answer what was set', () async {
    expect(await fake.ffmpegKitConfigGetFFmpegVersion(), 'n9.1');
    fake.ffmpegVersion = 'n8.1';
    expect(await fake.ffmpegKitConfigGetFFmpegVersion(), 'n8.1');
    await fake.ffmpegKitConfigSetLogLevel(48);
    expect(await fake.ffmpegKitFlutterInitializerGetLogLevel(), 48);
    await fake.ffmpegKitConfigSetSessionHistorySize(3);
    expect(await fake.ffmpegKitConfigGetSessionHistorySize(), 3);
    expect(
      await fake.ffmpegKitConfigRegisterNewFFmpegPipe(),
      isNot(await fake.ffmpegKitConfigRegisterNewFFmpegPipe()),
    );
  });

  test('calls are recorded with their arguments in order', () async {
    await fake.ffmpegKitConfigSetEnvironmentVariable('A', 'b');
    await fake.ffmpegKitConfigSetFontDirectory('/fonts', {'x': 'y'});
    expect(fake.calls.map((c) => c.method), [
      'ffmpegKitConfigSetEnvironmentVariable',
      'ffmpegKitConfigSetFontDirectory',
    ]);
    expect(fake.calls.first.arguments, ['A', 'b']);
    expect(fake.callsTo('ffmpegKitConfigSetFontDirectory').single.arguments, [
      '/fonts',
      {'x': 'y'},
    ]);
    expect(
      fake.calls.first.toString(),
      'ffmpegKitConfigSetEnvironmentVariable(A, b)',
    );
  });

  test(
    'a handler replaces the answer and the call is still recorded',
    () async {
      fake.handlers['ffmpegKitConfigGetFFmpegVersion'] = (_) => 'custom';
      fake.handlers['ffmpegKitConfigWriteToPipe'] = (arguments) async {
        expect(arguments, ['in', 'pipe']);
        return 7;
      };
      fake.handlers['ffmpegKitConfigEnableLogs'] = (_) =>
          throw StateError('no logs');

      expect(await fake.ffmpegKitConfigGetFFmpegVersion(), 'custom');
      expect(await fake.ffmpegKitConfigWriteToPipe('in', 'pipe'), 7);
      expect(fake.ffmpegKitConfigEnableLogs, throwsStateError);
      expect(fake.calls, hasLength(3));
    },
  );
}
