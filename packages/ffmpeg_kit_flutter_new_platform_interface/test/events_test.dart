import 'package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart';
import 'package:ffmpeg_kit_flutter_new_platform_interface/method_channel_ffmpeg_kit_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

const _sessionMap = {
  'sessionId': 7,
  'type': 3,
  'createTime': 1000,
  'startTime': 1500,
  'command': '-i in.mp4',
  'arguments': ['-i', 'in.mp4'],
  'mediaInformation': {'format': 'mp4'},
};

const _statisticsMap = {
  'sessionId': 7,
  'videoFrameNumber': 12,
  'videoFps': 24.5,
  'videoQuality': 28.0,
  'size': 3000000000,
  'time': 4000,
  'bitrate': 1200.5,
  'speed': 1.5,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlatformSession', () {
    test('reads every field of a native session map and writes it back', () {
      final session = PlatformSession.fromMap(_sessionMap);
      expect(session.sessionId, 7);
      expect(session.type, PlatformSessionType.mediaInformation);
      expect(session.createTime, 1000);
      expect(session.startTime, 1500);
      expect(session.command, '-i in.mp4');
      expect(session.arguments, ['-i', 'in.mp4']);
      expect(session.mediaInformation, {'format': 'mp4'});
      expect(session.toMap(), _sessionMap);
    });

    test('a map with the id only is an FFmpeg session without times', () {
      final session = PlatformSession.fromMap(const {'sessionId': 2});
      expect(session.type, PlatformSessionType.ffmpeg);
      expect(session.createTime, isNull);
      expect(session.arguments, isNull);
      expect(session.toMap(), {'sessionId': 2, 'type': 1});
    });
  });

  test('PlatformLog reads a native log map and writes it back', () {
    const map = {'sessionId': 3, 'level': 16, 'message': 'no such file\n'};
    final log = PlatformLog.fromMap(map);
    expect(log.sessionId, 3);
    expect(log.level, 16);
    expect(log.message, 'no such file\n');
    expect(log.toMap(), map);
  });

  group('PlatformStatistics', () {
    test('reads a native statistics map and writes it back', () {
      final statistics = PlatformStatistics.fromMap(_statisticsMap);
      expect(statistics.sessionId, 7);
      expect(statistics.videoFrameNumber, 12);
      expect(statistics.videoFps, 24.5);
      expect(statistics.videoQuality, 28.0);
      expect(statistics.size, 3000000000);
      expect(statistics.time, 4000);
      expect(statistics.bitrate, 1200.5);
      expect(statistics.speed, 1.5);
      expect(statistics.toMap(), _statisticsMap);
    });

    test('takes whole numbers for fractions and fractions for counts', () {
      final statistics = PlatformStatistics.fromMap(const {
        'sessionId': 1,
        'videoFrameNumber': 12.0,
        'videoFps': 25,
        'videoQuality': 0,
        'size': 2048.0,
        'time': 4000.0,
        'bitrate': 1200,
        'speed': 2,
      });
      expect(statistics.videoFrameNumber, 12);
      expect(statistics.videoFps, 25.0);
      expect(statistics.size, 2048);
      expect(statistics.time, 4000);
      expect(statistics.speed, 2.0);
    });
  });

  group('FFmpegKitEvent.decode', () {
    test('reads a log message', () {
      final events = FFmpegKitEvent.decode(const {
        'FFmpegKitLogCallbackEvent': {
          'sessionId': 3,
          'level': 32,
          'message': 'frame=1',
        },
      }).toList();
      expect(events, hasLength(1));
      final event = events.single as FFmpegKitLogEvent;
      expect(event.sessionId, 3);
      expect(event.log.level, 32);
      expect(event.log.message, 'frame=1');
    });

    test('reads a statistics message', () {
      final event =
          FFmpegKitEvent.decode(const {
                'FFmpegKitStatisticsCallbackEvent': _statisticsMap,
              }).single
              as FFmpegKitStatisticsEvent;
      expect(event.sessionId, 7);
      expect(event.statistics.size, 3000000000);
    });

    test('a completion with the whole session carries it', () {
      final event =
          FFmpegKitEvent.decode(const {
                'FFmpegKitCompleteCallbackEvent': _sessionMap,
              }).single
              as FFmpegKitCompleteEvent;
      expect(event.sessionId, 7);
      expect(event.session?.command, '-i in.mp4');
    });

    test('a completion with the id only carries no session', () {
      final event =
          FFmpegKitEvent.decode(const {
                'FFmpegKitCompleteCallbackEvent': {'sessionId': 9},
              }).single
              as FFmpegKitCompleteEvent;
      expect(event.sessionId, 9);
      expect(event.session, isNull);
    });

    test('gives nothing for a message it does not know', () {
      expect(FFmpegKitEvent.decode(null), isEmpty);
      expect(FFmpegKitEvent.decode('text'), isEmpty);
      expect(FFmpegKitEvent.decode(const {'Other': 1}), isEmpty);
    });

    test('every event encodes to the message it decodes from', () {
      const messages = [
        {
          'FFmpegKitLogCallbackEvent': {
            'sessionId': 3,
            'level': 32,
            'message': 'frame=1',
          },
        },
        {'FFmpegKitStatisticsCallbackEvent': _statisticsMap},
        {'FFmpegKitCompleteCallbackEvent': _sessionMap},
        {
          'FFmpegKitCompleteCallbackEvent': {'sessionId': 9},
        },
      ];
      for (final message in messages) {
        expect(FFmpegKitEvent.decode(message).single.encode(), message);
      }
    });
  });

  group('MethodChannelFFmpegKit.events', () {
    test('reads the event channel the native side registers', () async {
      final platform = MethodChannelFFmpegKit();
      expect(
        platform.eventChannel.name,
        'flutter.arthenica.com/ffmpeg_kit_event',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockStreamHandler(
        platform.eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, sink) {
            sink
              ..success(const {
                'FFmpegKitLogCallbackEvent': {
                  'sessionId': 1,
                  'level': 32,
                  'message': 'a',
                },
              })
              ..success(const {'Other': 1})
              ..success(const {
                'FFmpegKitCompleteCallbackEvent': {'sessionId': 1},
              })
              ..endOfStream();
          },
        ),
      );
      addTearDown(
        () => messenger.setMockStreamHandler(platform.eventChannel, null),
      );

      final events = await platform.events.toList();
      expect(events, hasLength(2));
      expect((events[0] as FFmpegKitLogEvent).log.message, 'a');
      expect((events[1] as FFmpegKitCompleteEvent).sessionId, 1);
    });

    test('is one stream for every caller', () {
      final platform = MethodChannelFFmpegKit();
      expect(platform.events, same(platform.events));
    });
  });

  test('events throws UnimplementedError until it is overridden', () {
    expect(() => _Bare().events, throwsUnimplementedError);
  });
}

class _Bare extends FFmpegKitPlatform {}
