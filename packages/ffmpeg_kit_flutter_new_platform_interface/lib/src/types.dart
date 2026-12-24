/// The kind of a native session.
enum PlatformSessionType {
  /// An `ffmpeg` run.
  ffmpeg(1),

  /// An `ffprobe` run.
  ffprobe(2),

  /// An `ffprobe` run whose output is parsed into media information.
  mediaInformation(3);

  const PlatformSessionType(this.value);

  /// The number the native side uses for this type.
  final int value;

  /// The type for the native [value]; [ffmpeg] when it is unknown or missing.
  static PlatformSessionType fromValue(Object? value) => switch (value) {
    2 => ffprobe,
    3 => mediaInformation,
    _ => ffmpeg,
  };
}

/// A session as the native side describes it in a map.
class PlatformSession {
  /// Creates a session description.
  const PlatformSession({
    required this.sessionId,
    this.type = PlatformSessionType.ffmpeg,
    this.createTime,
    this.startTime,
    this.command,
    this.arguments,
    this.mediaInformation,
  });

  /// Reads the map the native side builds for a session.
  factory PlatformSession.fromMap(Map<dynamic, dynamic> map) => PlatformSession(
    sessionId: (map['sessionId'] as num).toInt(),
    type: PlatformSessionType.fromValue(map['type']),
    createTime: (map['createTime'] as num?)?.toInt(),
    startTime: (map['startTime'] as num?)?.toInt(),
    command: map['command'] as String?,
    arguments: (map['arguments'] as List<dynamic>?)?.cast<String>(),
    mediaInformation: map['mediaInformation'] as Map<dynamic, dynamic>?,
  );

  /// The id the native side gave the session.
  final int sessionId;

  /// Whether this is an FFmpeg, FFprobe or media information session.
  final PlatformSessionType type;

  /// When the session was created, in milliseconds since the epoch.
  final int? createTime;

  /// When the session started to run, in milliseconds since the epoch.
  final int? startTime;

  /// The arguments joined into one command line.
  final String? command;

  /// The arguments one by one. Native libraries older than 9.1.1 leave this
  /// out.
  final List<String>? arguments;

  /// The parsed `ffprobe` output of a media information session.
  final Map<dynamic, dynamic>? mediaInformation;

  /// The map the native side would build for this session.
  Map<String, Object?> toMap() => {
    'sessionId': sessionId,
    'type': type.value,
    'createTime': ?createTime,
    'startTime': ?startTime,
    'command': ?command,
    'arguments': ?arguments,
    'mediaInformation': ?mediaInformation,
  };

  @override
  String toString() => 'PlatformSession(${toMap()})';
}

/// One log line of a session.
class PlatformLog {
  /// Creates a log line.
  const PlatformLog({
    required this.sessionId,
    required this.level,
    required this.message,
  });

  /// Reads the map the native side builds for a log line.
  factory PlatformLog.fromMap(Map<dynamic, dynamic> map) => PlatformLog(
    sessionId: (map['sessionId'] as num).toInt(),
    level: (map['level'] as num).toInt(),
    message: map['message'] as String,
  );

  /// The session the line belongs to.
  final int sessionId;

  /// FFmpeg's log level of the line: 32 is info, 16 error, 48 debug.
  final int level;

  /// The text of the line.
  final String message;

  /// The map the native side would build for this log line.
  Map<String, Object?> toMap() => {
    'sessionId': sessionId,
    'level': level,
    'message': message,
  };

  @override
  String toString() => 'PlatformLog(${toMap()})';
}

/// One progress report of an FFmpeg session.
class PlatformStatistics {
  /// Creates a progress report.
  const PlatformStatistics({
    required this.sessionId,
    this.videoFrameNumber = 0,
    this.videoFps = 0,
    this.videoQuality = 0,
    this.size = 0,
    this.time = 0,
    this.bitrate = 0,
    this.speed = 0,
  });

  /// Reads the map the native side builds for a progress report.
  factory PlatformStatistics.fromMap(Map<dynamic, dynamic> map) =>
      PlatformStatistics(
        sessionId: (map['sessionId'] as num).toInt(),
        videoFrameNumber: (map['videoFrameNumber'] as num).toInt(),
        videoFps: (map['videoFps'] as num).toDouble(),
        videoQuality: (map['videoQuality'] as num).toDouble(),
        size: (map['size'] as num).toInt(),
        time: (map['time'] as num).toInt(),
        bitrate: (map['bitrate'] as num).toDouble(),
        speed: (map['speed'] as num).toDouble(),
      );

  /// The session the report belongs to.
  final int sessionId;

  /// The number of video frames written so far.
  final int videoFrameNumber;

  /// The encoding rate in frames per second.
  final double videoFps;

  /// The quality (`q`) of the last video frame.
  final double videoQuality;

  /// The output size so far, in bytes.
  final int size;

  /// The output position so far, in milliseconds.
  final int time;

  /// The output bitrate in kbit/s.
  final double bitrate;

  /// The processing speed relative to playback speed.
  final double speed;

  /// The map the native side would build for this report.
  Map<String, Object?> toMap() => {
    'sessionId': sessionId,
    'videoFrameNumber': videoFrameNumber,
    'videoFps': videoFps,
    'videoQuality': videoQuality,
    'size': size,
    'time': time,
    'bitrate': bitrate,
    'speed': speed,
  };

  @override
  String toString() => 'PlatformStatistics(${toMap()})';
}

/// Something the native side reports while sessions run.
sealed class FFmpegKitEvent {
  const FFmpegKitEvent();

  /// The session the event belongs to.
  int get sessionId;

  /// Reads one message of the native event channel.
  ///
  /// A message is a map with one of the keys `FFmpegKitLogCallbackEvent`,
  /// `FFmpegKitStatisticsCallbackEvent` and `FFmpegKitCompleteCallbackEvent`.
  /// Anything else gives no events.
  static Iterable<FFmpegKitEvent> decode(Object? message) sync* {
    if (message is! Map<dynamic, dynamic>) {
      return;
    }
    final log = message['FFmpegKitLogCallbackEvent'];
    if (log is Map<dynamic, dynamic>) {
      yield FFmpegKitLogEvent(PlatformLog.fromMap(log));
    }
    final statistics = message['FFmpegKitStatisticsCallbackEvent'];
    if (statistics is Map<dynamic, dynamic>) {
      yield FFmpegKitStatisticsEvent(PlatformStatistics.fromMap(statistics));
    }
    final complete = message['FFmpegKitCompleteCallbackEvent'];
    if (complete is Map<dynamic, dynamic>) {
      yield FFmpegKitCompleteEvent(
        (complete['sessionId'] as num).toInt(),
        session: complete.containsKey('createTime')
            ? PlatformSession.fromMap(complete)
            : null,
      );
    }
  }

  /// The message the native event channel would send for this event.
  Map<String, Object?> encode();
}

/// A session wrote a log line.
final class FFmpegKitLogEvent extends FFmpegKitEvent {
  /// Creates the event for [log].
  const FFmpegKitLogEvent(this.log);

  /// The log line.
  final PlatformLog log;

  @override
  int get sessionId => log.sessionId;

  @override
  Map<String, Object?> encode() => {'FFmpegKitLogCallbackEvent': log.toMap()};

  @override
  String toString() => 'FFmpegKitLogEvent($log)';
}

/// An FFmpeg session reported its progress.
final class FFmpegKitStatisticsEvent extends FFmpegKitEvent {
  /// Creates the event for [statistics].
  const FFmpegKitStatisticsEvent(this.statistics);

  /// The progress report.
  final PlatformStatistics statistics;

  @override
  int get sessionId => statistics.sessionId;

  @override
  Map<String, Object?> encode() => {
    'FFmpegKitStatisticsCallbackEvent': statistics.toMap(),
  };

  @override
  String toString() => 'FFmpegKitStatisticsEvent($statistics)';
}

/// A session finished: it completed, failed or was cancelled.
final class FFmpegKitCompleteEvent extends FFmpegKitEvent {
  /// Creates the event for the session with [sessionId].
  const FFmpegKitCompleteEvent(this.sessionId, {this.session});

  @override
  final int sessionId;

  /// The finished session. Android, iOS and macOS send it; Linux and Windows
  /// send the id only, and the session is read with
  /// `ffmpegKitConfigGetSession`.
  final PlatformSession? session;

  @override
  Map<String, Object?> encode() => {
    'FFmpegKitCompleteCallbackEvent':
        session?.toMap() ?? {'sessionId': sessionId},
  };

  @override
  String toString() =>
      'FFmpegKitCompleteEvent($sessionId${session == null ? '' : ', $session'})';
}
