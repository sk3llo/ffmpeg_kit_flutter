/*
 * Copyright (c) 2021-2022 Taner Sener
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

/// The calls the `ffmpeg_kit_flutter_new` packages make to the native
/// FFmpegKit libraries.
library;

import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'method_channel_ffmpeg_kit_flutter.dart';
import 'src/types.dart';

export 'src/types.dart';

/// One method per call to the native FFmpegKit libraries.
///
/// Session ids are the ids the native side gave the sessions. Sessions, logs
/// and statistics come back as the maps the native side builds;
/// [PlatformSession], [PlatformLog] and [PlatformStatistics] read them. Every
/// member throws [UnimplementedError] until an implementation overrides it.
abstract class FFmpegKitPlatform extends PlatformInterface {
  /// Constructs a FFmpegKitPlatform.
  FFmpegKitPlatform() : super(token: _token);

  static final Object _token = Object();

  static FFmpegKitPlatform _instance = MethodChannelFFmpegKit();

  /// The default instance of [FFmpegKitPlatform] to use.
  ///
  /// Defaults to [MethodChannelFFmpegKit].
  static FFmpegKitPlatform get instance => _instance;

  /// Platform-specific plugins should set this with their own platform-specific
  /// class that extends [FFmpegKitPlatform] when they register
  /// themselves.
  static set instance(FFmpegKitPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// The logs, statistics and completions of every session, as the native side
  /// reports them.
  Stream<FFmpegKitEvent> get events {
    throw UnimplementedError('events has not been implemented!');
  }

  // AbstractSession

  /// Creates a native FFmpeg session for [argumentsArray] and returns it as a
  /// map, without starting it.
  Future<Map<dynamic, dynamic>?> abstractSessionCreateFFmpegSession(
    List<String> argumentsArray,
  ) async {
    throw UnimplementedError(
      'abstractSessionCreateFFmpegSession() has not been implemented!',
    );
  }

  /// Creates a native FFprobe session for [argumentsArray] and returns it as a
  /// map, without starting it.
  Future<Map<dynamic, dynamic>?> abstractSessionCreateFFprobeSession(
    List<String> argumentsArray,
  ) async {
    throw UnimplementedError(
      'abstractSessionCreateFFprobeSession() has not been implemented!',
    );
  }

  /// Creates a native media information session for [argumentsArray] and
  /// returns it as a map, without starting it.
  Future<Map<dynamic, dynamic>?> abstractSessionCreateMediaInformationSession(
    List<String> argumentsArray,
  ) async {
    throw UnimplementedError(
      'abstractSessionCreateMediaInformationSession()'
      ' has not been implemented!',
    );
  }

  /// The time the session ended, in milliseconds since the epoch, or null while
  /// it runs.
  Future<int?> abstractSessionGetEndTime(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetEndTime() has not been implemented!',
    );
  }

  /// How long the session ran, in milliseconds.
  Future<int?> abstractSessionGetDuration(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetDuration() has not been implemented!',
    );
  }

  /// The session's logs, after waiting up to [waitTimeout] milliseconds for
  /// logs still on their way.
  Future<List<dynamic>?> abstractSessionGetAllLogs(
    int? sessionId,
    int? waitTimeout,
  ) async {
    throw UnimplementedError(
      'abstractSessionGetAllLogs() has not been implemented!',
    );
  }

  /// The logs the session has received so far, without waiting.
  Future<List<dynamic>?> abstractSessionGetLogs(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetLogs() has not been implemented!',
    );
  }

  /// The session's log messages joined into one string, after waiting up to
  /// [waitTimeout] milliseconds for logs still on their way.
  Future<String?> abstractSessionGetAllLogsAsString(
    int? sessionId,
    int? waitTimeout,
  ) async {
    throw UnimplementedError(
      'abstractSessionGetAllLogsAsString() has not been implemented!',
    );
  }

  /// The session's state as the index of the native session state enum.
  Future<int?> abstractSessionGetState(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetState() has not been implemented!',
    );
  }

  /// The session's return code, or null if it has not finished.
  Future<int?> abstractSessionGetReturnCode(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetReturnCode() has not been implemented!',
    );
  }

  /// The stack trace of the error that made the session fail, or null if it did
  /// not fail.
  Future<String?> abstractSessionGetFailStackTrace(int? sessionId) async {
    throw UnimplementedError(
      'abstractSessionGetFailStackTrace() has not been implemented!',
    );
  }

  /// Whether logs or statistics of the session are still on their way from the
  /// native side.
  Future<bool> abstractSessionThereAreAsynchronousMessagesInTransmit(
    int? sessionId,
  ) async {
    throw UnimplementedError(
      'abstractSessionThereAreAsynchronousMessagesInTransmit()'
      ' has not been implemented!',
    );
  }

  // ArchDetect

  /// The architecture the native library was built for, such as `arm64-v8a`.
  Future<String> archDetectGetArch() async {
    throw UnimplementedError('archDetectGetArch() has not been implemented!');
  }

  // FFmpegKit

  /// Cancels every running session.
  Future<void> ffmpegKitCancel() async {
    throw UnimplementedError('ffmpegKitCancel() has not been implemented!');
  }

  /// Cancels the session with [sessionId].
  Future<void> ffmpegKitCancelSession(int sessionId) async {
    throw UnimplementedError(
      'ffmpegKitCancelSession() has not been implemented!',
    );
  }

  /// Every FFmpeg session in the session history, as maps.
  Future<List<dynamic>?> ffmpegKitListSessions() async {
    throw UnimplementedError(
      'ffmpegKitListSessions() has not been implemented!',
    );
  }

  // FFmpegKitConfig

  /// Sends the native libraries' output to the log and statistics callbacks.
  Future<void> ffmpegKitConfigEnableRedirection() async {
    throw UnimplementedError(
      'ffmpegKitConfigEnableRedirection() has not been implemented!',
    );
  }

  /// Stops sending the native libraries' output to the log and statistics
  /// callbacks.
  Future<void> ffmpegKitConfigDisableRedirection() async {
    throw UnimplementedError(
      'ffmpegKitConfigDisableRedirection() has not been implemented!',
    );
  }

  /// Sets the directory fontconfig reads its configuration from.
  Future<void> ffmpegKitConfigSetFontconfigConfigurationPath(
    String path,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetFontconfigConfigurationPath()'
      ' has not been implemented!',
    );
  }

  /// Registers the fonts in [path] with fontconfig, with optional font name
  /// replacements in [mapping].
  Future<void> ffmpegKitConfigSetFontDirectory(
    String path,
    Map<String, String>? mapping,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetFontDirectory() has not been implemented!',
    );
  }

  /// Registers the fonts in every directory of [fontDirectoryList] with
  /// fontconfig, with optional font name replacements in [mapping].
  Future<void> ffmpegKitConfigSetFontDirectoryList(
    List<String> fontDirectoryList,
    Map<String, String>? mapping,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetFontDirectoryList() has not been implemented!',
    );
  }

  /// Creates a named pipe a command can read from or write to, and returns its
  /// path.
  Future<String?> ffmpegKitConfigRegisterNewFFmpegPipe() async {
    throw UnimplementedError(
      'ffmpegKitConfigRegisterNewFFmpegPipe() has not been implemented!',
    );
  }

  /// Closes the named pipe at [ffmpegPipePath].
  Future<void> ffmpegKitConfigCloseFFmpegPipe(String ffmpegPipePath) async {
    throw UnimplementedError(
      'ffmpegKitConfigCloseFFmpegPipe() has not been implemented!',
    );
  }

  /// The version of FFmpeg in the native library.
  Future<String?> ffmpegKitConfigGetFFmpegVersion() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetFFmpegVersion() has not been implemented!',
    );
  }

  /// Whether the native library is an LTS build.
  Future<bool?> ffmpegKitConfigIsLTSBuild() async {
    throw UnimplementedError(
      'ffmpegKitConfigIsLTSBuild() has not been implemented!',
    );
  }

  /// The date the native library was built.
  Future<String?> ffmpegKitConfigGetBuildDate() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetBuildDate() has not been implemented!',
    );
  }

  /// Sets the environment variable [name] to [value] in the native process.
  Future<void> ffmpegKitConfigSetEnvironmentVariable(
    String name,
    String value,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetEnvironmentVariable() has not been implemented!',
    );
  }

  /// Tells the native library not to handle [signal], given as the index of the
  /// signal enum.
  Future<void> ffmpegKitConfigIgnoreSignal(int signal) async {
    throw UnimplementedError(
      'ffmpegKitConfigIgnoreSignal() has not been implemented!',
    );
  }

  /// Starts the FFmpeg session with [sessionId] in the background and returns
  /// at once.
  Future<void> ffmpegKitConfigAsyncFFmpegExecute(int? sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigAsyncFFmpegExecute() has not been implemented!',
    );
  }

  /// Starts the FFprobe session with [sessionId] in the background and returns
  /// at once.
  Future<void> ffmpegKitConfigAsyncFFprobeExecute(int? sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigAsyncFFprobeExecute() has not been implemented!',
    );
  }

  /// Starts the media information session with [sessionId] in the background
  /// and returns at once.
  Future<void> ffmpegKitConfigAsyncGetMediaInformationExecute(
    int? sessionId,
    int? waitTimeout,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigAsyncGetMediaInformationExecute()'
      ' has not been implemented!',
    );
  }

  /// Runs the FFmpeg session with [sessionId] and completes when it ends.
  Future<void> ffmpegKitConfigFFmpegExecute(int? sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigFFmpegExecute() has not been implemented!',
    );
  }

  /// Runs the FFprobe session with [sessionId] and completes when it ends.
  Future<void> ffmpegKitConfigFFprobeExecute(int? sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigFFprobeExecute() has not been implemented!',
    );
  }

  /// Runs the media information session with [sessionId] and completes when it
  /// ends.
  Future<void> ffmpegKitConfigGetMediaInformationExecute(
    int? sessionId,
    int? waitTimeout,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigGetMediaInformationExecute()'
      ' has not been implemented!',
    );
  }

  /// Sets the log level, as an FFmpeg `AV_LOG_*` value.
  Future<void> ffmpegKitConfigSetLogLevel(int logLevel) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetLogLevel() has not been implemented!',
    );
  }

  /// How many sessions the session history keeps.
  Future<int?> ffmpegKitConfigGetSessionHistorySize() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetSessionHistorySize() has not been implemented!',
    );
  }

  /// Sets how many sessions the session history keeps.
  Future<void> ffmpegKitConfigSetSessionHistorySize(
    int sessionHistorySize,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSetSessionHistorySize() has not been implemented!',
    );
  }

  /// The session with [sessionId] as a map, or null if the history no longer
  /// holds it.
  Future<Map<dynamic, dynamic>?> ffmpegKitConfigGetSession(
    int sessionId,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigGetSession() has not been implemented!',
    );
  }

  /// The most recently created session as a map.
  Future<Map<dynamic, dynamic>?> ffmpegKitConfigGetLastSession() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetLastSession() has not been implemented!',
    );
  }

  /// The most recently completed session as a map.
  Future<Map<dynamic, dynamic>?>
  ffmpegKitConfigGetLastCompletedSession() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetLastCompletedSession() has not been implemented!',
    );
  }

  /// Every session in the session history, as maps.
  Future<List<dynamic>?> ffmpegKitConfigGetSessions() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetSessions() has not been implemented!',
    );
  }

  /// Empties the session history.
  Future<void> clearSessions() async {
    throw UnimplementedError('clearSessions() has not been implemented!');
  }

  /// The sessions in the state with index [sessionState], as maps.
  Future<List<dynamic>?> ffmpegKitConfigGetSessionsByState(
    int sessionState,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigGetSessionsByState() has not been implemented!',
    );
  }

  /// How many logs and statistics of the session are still on their way from
  /// the native side.
  Future<int?> ffmpegKitConfigMessagesInTransmit(int sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigMessagesInTransmit() has not been implemented!',
    );
  }

  /// Starts the delivery of log events.
  Future<void> ffmpegKitConfigEnableLogs() async {
    throw UnimplementedError(
      'ffmpegKitConfigEnableLogs() has not been implemented!',
    );
  }

  /// Stops the delivery of log events.
  Future<void> ffmpegKitConfigDisableLogs() async {
    throw UnimplementedError(
      'ffmpegKitConfigDisableLogs() has not been implemented!',
    );
  }

  /// Starts the delivery of statistics events.
  Future<void> ffmpegKitConfigEnableStatistics() async {
    throw UnimplementedError(
      'ffmpegKitConfigEnableStatistics() has not been implemented!',
    );
  }

  /// Stops the delivery of statistics events.
  Future<void> ffmpegKitConfigDisableStatistics() async {
    throw UnimplementedError(
      'ffmpegKitConfigDisableStatistics() has not been implemented!',
    );
  }

  /// The name of the platform the native side runs on, such as `android`.
  Future<String?> ffmpegKitConfigGetPlatform() async {
    throw UnimplementedError(
      'ffmpegKitConfigGetPlatform() has not been implemented!',
    );
  }

  /// Copies the file at [inputPath] into the pipe at [pipePath] and returns the
  /// exit code of the copy.
  Future<int?> ffmpegKitConfigWriteToPipe(
    String inputPath,
    String pipePath,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigWriteToPipe() has not been implemented!',
    );
  }

  /// Android only. Opens the system file picker to choose a document to read
  /// and returns its URI.
  Future<String?> ffmpegKitConfigSelectDocumentForRead(
    String? type,
    List<String>? extraTypes,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSelectDocumentForRead() has not been implemented!',
    );
  }

  /// Android only. Opens the system file picker to create a document to write
  /// and returns its URI.
  Future<String?> ffmpegKitConfigSelectDocumentForWrite(
    String? title,
    String? type,
    List<String>? extraTypes,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigSelectDocumentForWrite() has not been implemented!',
    );
  }

  /// Android only. Turns the Storage Access Framework URI [uriString] into a
  /// `saf:` path a command can use.
  Future<String?> ffmpegKitConfigGetSafParameter(
    String uriString,
    String openMode,
  ) async {
    throw UnimplementedError(
      'ffmpegKitConfigGetSafParameter() has not been implemented!',
    );
  }

  // FFmpegKitFlutterInitializer

  /// The log level the native side is set to, as an FFmpeg `AV_LOG_*` value.
  Future<int?> ffmpegKitFlutterInitializerGetLogLevel() async {
    throw UnimplementedError(
      'ffmpegKitFlutterInitializerGetLogLevel() has not been implemented!',
    );
  }

  // FFmpegSession

  /// The session's statistics, after waiting up to [waitTimeout] milliseconds
  /// for statistics still on their way.
  Future<List<dynamic>?> ffmpegSessionGetAllStatistics(
    int? sessionId,
    int? waitTimeout,
  ) async {
    throw UnimplementedError(
      'ffmpegSessionGetAllStatistics() has not been implemented!',
    );
  }

  /// The statistics the session has received so far, without waiting.
  Future<List<dynamic>?> ffmpegSessionGetStatistics(int? sessionId) async {
    throw UnimplementedError(
      'ffmpegSessionGetStatistics() has not been implemented!',
    );
  }

  // FFprobeKit

  /// Every FFprobe session in the session history, as maps.
  Future<List<dynamic>?> ffprobeKitListFFprobeSessions() async {
    throw UnimplementedError(
      'ffprobeKitListFFprobeSessions() has not been implemented!',
    );
  }

  /// Every media information session in the session history, as maps.
  Future<List<dynamic>?> ffprobeKitListMediaInformationSessions() async {
    throw UnimplementedError(
      'ffprobeKitListMediaInformationSessions() has not been implemented!',
    );
  }

  // MediaInformationJsonParser

  /// Parses FFprobe's JSON output into a media information map, or returns null
  /// if it cannot be parsed.
  Future<Map<dynamic, dynamic>?> mediaInformationJsonParserFrom(
    String ffprobeJsonOutput,
  ) async {
    throw UnimplementedError(
      'mediaInformationJsonParserFrom() has not been implemented!',
    );
  }

  /// Parses FFprobe's JSON output into a media information map, and throws if
  /// it cannot be parsed.
  Future<Map<dynamic, dynamic>?> mediaInformationJsonParserFromWithError(
    String ffprobeJsonOutput,
  ) async {
    throw UnimplementedError(
      'mediaInformationJsonParserFromWithError() has not been implemented!',
    );
  }

  /// The media information the session extracted, as a map, or null if it has
  /// none.
  Future<Map<dynamic, dynamic>?> mediaInformationSessionGetMediaInformation(
    int? sessionId,
  ) async {
    throw UnimplementedError(
      'mediaInformationSessionGetMediaInformation() '
      'has not been implemented!',
    );
  }

  /// The name of the FFmpegKit package the native library was built as, such as
  /// `full-gpl`.
  Future<String?> getPackageName() async {
    throw UnimplementedError('getPackageName() has not been implemented!');
  }

  /// The names of the external libraries the native library was built with.
  Future<List<dynamic>?> getExternalLibraries() async {
    throw UnimplementedError(
      'getExternalLibraries() has not been implemented!',
    );
  }

  // Session lifetime

  /// Drops the native session the plugin kept for a session object the app no
  /// longer holds.
  Future<void> ffmpegKitConfigReleaseSession(int sessionId) async {
    throw UnimplementedError(
      'ffmpegKitConfigReleaseSession() has not been implemented!',
    );
  }
}
