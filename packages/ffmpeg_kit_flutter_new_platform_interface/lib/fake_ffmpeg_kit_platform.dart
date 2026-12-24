/// A stand-in for the native FFmpegKit libraries, for tests.
library;

import 'dart:async';
import 'dart:convert';

import 'ffmpeg_kit_flutter_new_platform_interface.dart';

/// One call a [FakeFFmpegKitPlatform] received.
class FakeCall {
  /// Creates the record of a call to [method] with [arguments].
  const FakeCall(this.method, this.arguments);

  /// The name of the [FFmpegKitPlatform] method.
  final String method;

  /// The arguments in the order the method declares them.
  final List<Object?> arguments;

  @override
  String toString() => '$method(${arguments.join(', ')})';
}

/// A session a [FakeFFmpegKitPlatform] keeps.
class FakeSession {
  FakeSession._(this.sessionId, this.type, this.arguments, this.createTime);

  /// The session's id.
  final int sessionId;

  /// Whether this is an FFmpeg, FFprobe or media information session.
  final PlatformSessionType type;

  /// The arguments the session was created with.
  final List<String> arguments;

  /// When the session was created, in milliseconds since the epoch.
  final int createTime;

  /// When the session started to run, in milliseconds since the epoch.
  int? startTime;

  /// When the session finished, in milliseconds since the epoch.
  int? endTime;

  /// 0 created, 1 running, 2 failed, 3 completed.
  int state = 0;

  /// The session's return code once it has finished: 0 success, 255 cancelled.
  int? returnCode;

  /// The stack trace of a session that failed.
  String? failStackTrace;

  /// The log lines emitted for the session.
  final List<PlatformLog> logs = [];

  /// The progress reports emitted for the session.
  final List<PlatformStatistics> statistics = [];

  /// What `mediaInformationSessionGetMediaInformation` answers.
  Map<dynamic, dynamic>? mediaInformation;

  /// The session as the native side would describe it.
  PlatformSession toPlatformSession() => PlatformSession(
    sessionId: sessionId,
    type: type,
    createTime: createTime,
    startTime: startTime,
    command: arguments.join(' '),
    arguments: arguments,
    mediaInformation: mediaInformation,
  );
}

/// An [FFmpegKitPlatform] that keeps sessions in memory and runs nothing.
///
/// Set it as [FFmpegKitPlatform.instance] before the first FFmpegKit call of a
/// test. A session that is executed finishes with [returnCodeOnExecute]; set
/// [completeOnExecute] to false to finish it with [completeSession] instead.
/// [emitLog] and [emitStatistics] deliver what a running session would report.
/// [calls] lists every call received, and [handlers] replaces the answer of a
/// method by its name.
class FakeFFmpegKitPlatform extends FFmpegKitPlatform {
  /// Every call received, oldest first.
  final List<FakeCall> calls = [];

  /// Answers by method name, used in place of the fake's own. A handler gets
  /// the call's arguments in the order the method declares them.
  final Map<String, FutureOr<Object?> Function(List<Object?> arguments)>
  handlers = {};

  /// The sessions created and not yet released or cleared, by id.
  final Map<int, FakeSession> sessions = {};

  /// Whether executing a session finishes it at once.
  bool completeOnExecute = true;

  /// The return code of a session that [completeOnExecute] finishes.
  int returnCodeOnExecute = 0;

  /// What `ffmpegKitConfigGetFFmpegVersion` answers.
  String ffmpegVersion = 'n9.1';

  /// What `ffmpegKitConfigGetPlatform` answers.
  String platform = 'fake';

  /// What `archDetectGetArch` answers.
  String arch = 'fake';

  /// What `getPackageName` answers.
  String packageName = 'full-gpl';

  /// What `ffmpegKitConfigGetBuildDate` answers.
  String buildDate = '20260101';

  /// What `getExternalLibraries` answers.
  List<String> externalLibraries = [];

  /// The log level, as `ffmpegKitConfigSetLogLevel` last set it. 32 is info.
  int logLevel = 32;

  /// The session history size, as `ffmpegKitConfigSetSessionHistorySize` last
  /// set it.
  int sessionHistorySize = 10;

  final StreamController<FFmpegKitEvent> _events =
      StreamController<FFmpegKitEvent>.broadcast(sync: true);
  int _lastSessionId = 0;
  int _lastPipe = 0;

  @override
  Stream<FFmpegKitEvent> get events => _events.stream;

  /// The calls to [method], oldest first.
  List<FakeCall> callsTo(String method) => [
    for (final call in calls)
      if (call.method == method) call,
  ];

  /// Delivers a log line of the session with [sessionId].
  void emitLog(int sessionId, String message, {int level = 32}) {
    final log = PlatformLog(
      sessionId: sessionId,
      level: level,
      message: message,
    );
    sessions[sessionId]?.logs.add(log);
    _events.add(FFmpegKitLogEvent(log));
  }

  /// Delivers a progress report of the session it names.
  void emitStatistics(PlatformStatistics statistics) {
    sessions[statistics.sessionId]?.statistics.add(statistics);
    _events.add(FFmpegKitStatisticsEvent(statistics));
  }

  /// Finishes the session with [sessionId] and delivers its completion.
  ///
  /// With a [failStackTrace] the session fails; otherwise it completes with
  /// [returnCode].
  void completeSession(
    int sessionId, {
    int returnCode = 0,
    String? failStackTrace,
  }) {
    final session = sessions[sessionId];
    if (session != null) {
      session
        ..startTime ??= _now()
        ..endTime = _now()
        ..failStackTrace = failStackTrace
        ..state = failStackTrace == null ? 3 : 2
        ..returnCode = failStackTrace == null ? returnCode : null;
    }
    _events.add(
      FFmpegKitCompleteEvent(sessionId, session: session?.toPlatformSession()),
    );
  }

  int _now() => DateTime.now().millisecondsSinceEpoch;

  Future<T> _call<T>(
    String method,
    List<Object?> arguments,
    FutureOr<T> Function() answer,
  ) async {
    calls.add(FakeCall(method, arguments));
    final handler = handlers[method];
    if (handler != null) {
      return await handler(arguments) as T;
    }
    return answer();
  }

  Map<dynamic, dynamic> _create(
    PlatformSessionType type,
    List<String> arguments,
  ) {
    final session = FakeSession._(
      ++_lastSessionId,
      type,
      List.of(arguments),
      _now(),
    );
    sessions[session.sessionId] = session;
    return session.toPlatformSession().toMap();
  }

  void _execute(int? sessionId, {required bool asynchronous}) {
    final session = sessions[sessionId];
    if (session == null) {
      return;
    }
    session
      ..state = 1
      ..startTime = _now();
    if (!completeOnExecute) {
      return;
    }
    void complete() {
      if (session.state == 1) {
        completeSession(session.sessionId, returnCode: returnCodeOnExecute);
      }
    }

    if (asynchronous) {
      scheduleMicrotask(complete);
    } else {
      complete();
    }
  }

  List<dynamic> _sessionMaps(bool Function(FakeSession session) test) => [
    for (final session in sessions.values)
      if (test(session)) session.toPlatformSession().toMap(),
  ];

  // AbstractSession

  @override
  Future<Map<dynamic, dynamic>?> abstractSessionCreateFFmpegSession(
    List<String> argumentsArray,
  ) => _call('abstractSessionCreateFFmpegSession', [
    argumentsArray,
  ], () => _create(PlatformSessionType.ffmpeg, argumentsArray));

  @override
  Future<Map<dynamic, dynamic>?> abstractSessionCreateFFprobeSession(
    List<String> argumentsArray,
  ) => _call('abstractSessionCreateFFprobeSession', [
    argumentsArray,
  ], () => _create(PlatformSessionType.ffprobe, argumentsArray));

  @override
  Future<Map<dynamic, dynamic>?> abstractSessionCreateMediaInformationSession(
    List<String> argumentsArray,
  ) => _call('abstractSessionCreateMediaInformationSession', [
    argumentsArray,
  ], () => _create(PlatformSessionType.mediaInformation, argumentsArray));

  @override
  Future<int?> abstractSessionGetEndTime(int? sessionId) => _call(
    'abstractSessionGetEndTime',
    [sessionId],
    () => sessions[sessionId]?.endTime,
  );

  @override
  Future<int?> abstractSessionGetDuration(int? sessionId) =>
      _call('abstractSessionGetDuration', [sessionId], () {
        final session = sessions[sessionId];
        final start = session?.startTime;
        final end = session?.endTime;
        return start == null || end == null ? 0 : end - start;
      });

  @override
  Future<List<dynamic>?> abstractSessionGetAllLogs(
    int? sessionId,
    int? waitTimeout,
  ) => _call('abstractSessionGetAllLogs', [
    sessionId,
    waitTimeout,
  ], () => _logMaps(sessionId));

  @override
  Future<List<dynamic>?> abstractSessionGetLogs(int? sessionId) =>
      _call('abstractSessionGetLogs', [sessionId], () => _logMaps(sessionId));

  List<dynamic> _logMaps(int? sessionId) => [
    for (final log in sessions[sessionId]?.logs ?? const <PlatformLog>[])
      log.toMap(),
  ];

  @override
  Future<String?> abstractSessionGetAllLogsAsString(
    int? sessionId,
    int? waitTimeout,
  ) => _call(
    'abstractSessionGetAllLogsAsString',
    [sessionId, waitTimeout],
    () => [
      for (final log in sessions[sessionId]?.logs ?? const <PlatformLog>[])
        log.message,
    ].join(),
  );

  @override
  Future<int?> abstractSessionGetState(int? sessionId) => _call(
    'abstractSessionGetState',
    [sessionId],
    () => sessions[sessionId]?.state,
  );

  @override
  Future<int?> abstractSessionGetReturnCode(int? sessionId) => _call(
    'abstractSessionGetReturnCode',
    [sessionId],
    () => sessions[sessionId]?.returnCode,
  );

  @override
  Future<String?> abstractSessionGetFailStackTrace(int? sessionId) => _call(
    'abstractSessionGetFailStackTrace',
    [sessionId],
    () => sessions[sessionId]?.failStackTrace,
  );

  @override
  Future<bool> abstractSessionThereAreAsynchronousMessagesInTransmit(
    int? sessionId,
  ) => _call('abstractSessionThereAreAsynchronousMessagesInTransmit', [
    sessionId,
  ], () => false);

  // ArchDetect

  @override
  Future<String> archDetectGetArch() =>
      _call('archDetectGetArch', [], () => arch);

  // FFmpegKit

  @override
  Future<void> ffmpegKitCancel() => _call('ffmpegKitCancel', [], () {
    for (final session in sessions.values.toList()) {
      if (session.state == 1) {
        completeSession(session.sessionId, returnCode: 255);
      }
    }
  });

  @override
  Future<void> ffmpegKitCancelSession(int sessionId) =>
      _call('ffmpegKitCancelSession', [sessionId], () {
        if (sessions[sessionId]?.state == 1) {
          completeSession(sessionId, returnCode: 255);
        }
      });

  @override
  Future<List<dynamic>?> ffmpegKitListSessions() => _call(
    'ffmpegKitListSessions',
    [],
    () => _sessionMaps((s) => s.type == PlatformSessionType.ffmpeg),
  );

  // FFmpegKitConfig

  @override
  Future<void> ffmpegKitConfigEnableRedirection() =>
      _call('ffmpegKitConfigEnableRedirection', [], () {});

  @override
  Future<void> ffmpegKitConfigDisableRedirection() =>
      _call('ffmpegKitConfigDisableRedirection', [], () {});

  @override
  Future<void> ffmpegKitConfigSetFontconfigConfigurationPath(String path) =>
      _call('ffmpegKitConfigSetFontconfigConfigurationPath', [path], () {});

  @override
  Future<void> ffmpegKitConfigSetFontDirectory(
    String path,
    Map<String, String>? mapping,
  ) => _call('ffmpegKitConfigSetFontDirectory', [path, mapping], () {});

  @override
  Future<void> ffmpegKitConfigSetFontDirectoryList(
    List<String> fontDirectoryList,
    Map<String, String>? mapping,
  ) => _call('ffmpegKitConfigSetFontDirectoryList', [
    fontDirectoryList,
    mapping,
  ], () {});

  @override
  Future<String?> ffmpegKitConfigRegisterNewFFmpegPipe() => _call(
    'ffmpegKitConfigRegisterNewFFmpegPipe',
    [],
    () => 'fake_pipe_${++_lastPipe}',
  );

  @override
  Future<void> ffmpegKitConfigCloseFFmpegPipe(String ffmpegPipePath) =>
      _call('ffmpegKitConfigCloseFFmpegPipe', [ffmpegPipePath], () {});

  @override
  Future<String?> ffmpegKitConfigGetFFmpegVersion() =>
      _call('ffmpegKitConfigGetFFmpegVersion', [], () => ffmpegVersion);

  @override
  Future<bool?> ffmpegKitConfigIsLTSBuild() =>
      _call('ffmpegKitConfigIsLTSBuild', [], () => false);

  @override
  Future<String?> ffmpegKitConfigGetBuildDate() =>
      _call('ffmpegKitConfigGetBuildDate', [], () => buildDate);

  @override
  Future<void> ffmpegKitConfigSetEnvironmentVariable(
    String name,
    String value,
  ) => _call('ffmpegKitConfigSetEnvironmentVariable', [name, value], () {});

  @override
  Future<void> ffmpegKitConfigIgnoreSignal(int signal) =>
      _call('ffmpegKitConfigIgnoreSignal', [signal], () {});

  @override
  Future<void> ffmpegKitConfigAsyncFFmpegExecute(int? sessionId) => _call(
    'ffmpegKitConfigAsyncFFmpegExecute',
    [sessionId],
    () => _execute(sessionId, asynchronous: true),
  );

  @override
  Future<void> ffmpegKitConfigAsyncFFprobeExecute(int? sessionId) => _call(
    'ffmpegKitConfigAsyncFFprobeExecute',
    [sessionId],
    () => _execute(sessionId, asynchronous: true),
  );

  @override
  Future<void> ffmpegKitConfigAsyncGetMediaInformationExecute(
    int? sessionId,
    int? waitTimeout,
  ) => _call('ffmpegKitConfigAsyncGetMediaInformationExecute', [
    sessionId,
    waitTimeout,
  ], () => _execute(sessionId, asynchronous: true));

  @override
  Future<void> ffmpegKitConfigFFmpegExecute(int? sessionId) => _call(
    'ffmpegKitConfigFFmpegExecute',
    [sessionId],
    () => _execute(sessionId, asynchronous: false),
  );

  @override
  Future<void> ffmpegKitConfigFFprobeExecute(int? sessionId) => _call(
    'ffmpegKitConfigFFprobeExecute',
    [sessionId],
    () => _execute(sessionId, asynchronous: false),
  );

  @override
  Future<void> ffmpegKitConfigGetMediaInformationExecute(
    int? sessionId,
    int? waitTimeout,
  ) => _call('ffmpegKitConfigGetMediaInformationExecute', [
    sessionId,
    waitTimeout,
  ], () => _execute(sessionId, asynchronous: false));

  @override
  Future<void> ffmpegKitConfigSetLogLevel(int logLevel) =>
      _call('ffmpegKitConfigSetLogLevel', [logLevel], () {
        this.logLevel = logLevel;
      });

  @override
  Future<int?> ffmpegKitConfigGetSessionHistorySize() => _call(
    'ffmpegKitConfigGetSessionHistorySize',
    [],
    () => sessionHistorySize,
  );

  @override
  Future<void> ffmpegKitConfigSetSessionHistorySize(int sessionHistorySize) =>
      _call('ffmpegKitConfigSetSessionHistorySize', [sessionHistorySize], () {
        this.sessionHistorySize = sessionHistorySize;
      });

  @override
  Future<Map<dynamic, dynamic>?> ffmpegKitConfigGetSession(int sessionId) =>
      _call('ffmpegKitConfigGetSession', [
        sessionId,
      ], () => sessions[sessionId]?.toPlatformSession().toMap());

  @override
  Future<Map<dynamic, dynamic>?> ffmpegKitConfigGetLastSession() => _call(
    'ffmpegKitConfigGetLastSession',
    [],
    () => sessions.values.lastOrNull?.toPlatformSession().toMap(),
  );

  @override
  Future<List<dynamic>?> ffmpegKitConfigGetSessions() =>
      _call('ffmpegKitConfigGetSessions', [], () => _sessionMaps((_) => true));

  @override
  Future<void> clearSessions() => _call('clearSessions', [], sessions.clear);

  @override
  Future<List<dynamic>?> ffmpegKitConfigGetSessionsByState(int sessionState) =>
      _call('ffmpegKitConfigGetSessionsByState', [
        sessionState,
      ], () => _sessionMaps((s) => s.state == sessionState));

  @override
  Future<int?> ffmpegKitConfigMessagesInTransmit(int sessionId) =>
      _call('ffmpegKitConfigMessagesInTransmit', [sessionId], () => 0);

  @override
  Future<void> ffmpegKitConfigEnableLogs() =>
      _call('ffmpegKitConfigEnableLogs', [], () {});

  @override
  Future<void> ffmpegKitConfigDisableLogs() =>
      _call('ffmpegKitConfigDisableLogs', [], () {});

  @override
  Future<void> ffmpegKitConfigEnableStatistics() =>
      _call('ffmpegKitConfigEnableStatistics', [], () {});

  @override
  Future<void> ffmpegKitConfigDisableStatistics() =>
      _call('ffmpegKitConfigDisableStatistics', [], () {});

  @override
  Future<String?> ffmpegKitConfigGetPlatform() =>
      _call('ffmpegKitConfigGetPlatform', [], () => platform);

  @override
  Future<int?> ffmpegKitConfigWriteToPipe(String inputPath, String pipePath) =>
      _call('ffmpegKitConfigWriteToPipe', [inputPath, pipePath], () => 0);

  @override
  Future<String?> ffmpegKitConfigSelectDocumentForRead(
    String? type,
    List<String>? extraTypes,
  ) => _call('ffmpegKitConfigSelectDocumentForRead', [
    type,
    extraTypes,
  ], () => null);

  @override
  Future<String?> ffmpegKitConfigSelectDocumentForWrite(
    String? title,
    String? type,
    List<String>? extraTypes,
  ) => _call('ffmpegKitConfigSelectDocumentForWrite', [
    title,
    type,
    extraTypes,
  ], () => null);

  @override
  Future<String?> ffmpegKitConfigGetSafParameter(
    String uriString,
    String openMode,
  ) => _call('ffmpegKitConfigGetSafParameter', [
    uriString,
    openMode,
  ], () => null);

  // FFmpegKitFlutterInitializer

  @override
  Future<int?> ffmpegKitFlutterInitializerGetLogLevel() =>
      _call('ffmpegKitFlutterInitializerGetLogLevel', [], () => logLevel);

  // FFmpegSession

  @override
  Future<List<dynamic>?> ffmpegSessionGetAllStatistics(
    int? sessionId,
    int? waitTimeout,
  ) => _call('ffmpegSessionGetAllStatistics', [
    sessionId,
    waitTimeout,
  ], () => _statisticsMaps(sessionId));

  @override
  Future<List<dynamic>?> ffmpegSessionGetStatistics(int? sessionId) => _call(
    'ffmpegSessionGetStatistics',
    [sessionId],
    () => _statisticsMaps(sessionId),
  );

  List<dynamic> _statisticsMaps(int? sessionId) => [
    for (final statistics
        in sessions[sessionId]?.statistics ?? const <PlatformStatistics>[])
      statistics.toMap(),
  ];

  // FFprobeKit

  @override
  Future<List<dynamic>?> ffprobeKitListFFprobeSessions() => _call(
    'ffprobeKitListFFprobeSessions',
    [],
    () => _sessionMaps((s) => s.type == PlatformSessionType.ffprobe),
  );

  @override
  Future<List<dynamic>?> ffprobeKitListMediaInformationSessions() => _call(
    'ffprobeKitListMediaInformationSessions',
    [],
    () => _sessionMaps((s) => s.type == PlatformSessionType.mediaInformation),
  );

  // MediaInformationJsonParser

  @override
  Future<Map<dynamic, dynamic>?> mediaInformationJsonParserFrom(
    String ffprobeJsonOutput,
  ) => _call('mediaInformationJsonParserFrom', [ffprobeJsonOutput], () {
    try {
      return jsonDecode(ffprobeJsonOutput) as Map<dynamic, dynamic>?;
    } on FormatException {
      return null;
    }
  });

  @override
  Future<Map<dynamic, dynamic>?> mediaInformationJsonParserFromWithError(
    String ffprobeJsonOutput,
  ) => _call('mediaInformationJsonParserFromWithError', [
    ffprobeJsonOutput,
  ], () => jsonDecode(ffprobeJsonOutput) as Map<dynamic, dynamic>?);

  // MediaInformationSession

  @override
  Future<Map<dynamic, dynamic>?> mediaInformationSessionGetMediaInformation(
    int? sessionId,
  ) => _call('mediaInformationSessionGetMediaInformation', [
    sessionId,
  ], () => sessions[sessionId]?.mediaInformation);

  // Packages

  @override
  Future<String?> getPackageName() =>
      _call('getPackageName', [], () => packageName);

  @override
  Future<List<dynamic>?> getExternalLibraries() =>
      _call('getExternalLibraries', [], () => externalLibraries);

  @override
  Future<void> ffmpegKitConfigReleaseSession(int sessionId) =>
      _call('ffmpegKitConfigReleaseSession', [sessionId], () {
        sessions.remove(sessionId);
      });
}
