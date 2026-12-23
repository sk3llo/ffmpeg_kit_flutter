## 2.0.2

* **The method channel comes from `ffmpeg_kit_flutter_new_platform_interface`**, maintained in this repository, in place of `ffmpeg_kit_flutter_platform_interface`. Nothing changes for apps that use the plugin's own API. Code that imports the old package directly, for example to set a fake `FFmpegKitPlatform.instance` in tests, imports `package:ffmpeg_kit_flutter_new_platform_interface/ffmpeg_kit_flutter_new_platform_interface.dart` instead.
* The Dart code is formatted with `dart format`. No behaviour change.
* FFmpeg is still n9.1. Android uses `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.1`; iOS, macOS, Linux and Windows use the `9.1.1-converter-gpl` release.

## 2.0.1

* **Statistics report the right size past 2 GB** ([#206](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/206)). Once a session's output passed 2 GB, `Statistics.getSize()` turned negative on Windows and wrapped to a small number on Android. Both now report the size in full.
* **A log level above info delivers its lines on iOS, macOS, Linux and Windows** ([#207](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/207)). After `FFmpegKitConfig.setLogLevel(Level.avLogDebug)` or `avLogVerbose`, a session still delivered only the lines of the info level and below. Android was not affected.
* **A session read back keeps arguments that contain spaces or quotes** ([#204](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/204)). `getArguments()` on a session from `FFmpegKitConfig.getSession()`, `getSessions()` and the other lookups returned `title=two words` as two arguments. The native side now sends the argument list itself.
* **Android: the libraries are fully aligned for 16 KB page devices.** Every arm64-v8a and x86_64 library of FFmpegKit and FFmpeg now also ends its read-only-after-load (RELRO) segment on a 16 KB boundary; the load segments already were.
* **iOS: no disk space reason in the privacy manifests.** The video, full and full-gpl frameworks no longer call the file system information functions Apple lists under disk space, so their `PrivacyInfo.xcprivacy` declares file timestamps only.
* **Windows: the bundled third-party libraries are MSYS2's current ones**, x265 4.4 among them. The bundle's `LICENSES/NOTICE.txt` lists each with its version and source.
* FFmpeg is still n9.1. Android uses `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.1`; iOS, macOS, Linux and Windows use the `9.1.1-converter-gpl` release.

## 2.0.0

* **FFmpeg 9.1, stable.** The FFmpeg 9.1 of the betas, now a stable release. Android uses `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.0`; iOS, macOS, Linux and Windows use the `9.1-converter-gpl` release. Coming from FFmpeg 8.1? Read [Migrating from 8.1](README.md#migrating-from-81): HTTPS certificates are now checked, and some `ffmpeg` options are gone.
* **Linux: runs on Ubuntu 24.04** ([#190](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/190)). The bundle used Ubuntu 22.04's codec libraries at their exact versions, so FFmpeg couldn't load where those don't exist, Ubuntu 24.04 included. Now the bundle carries them, and needs only glibc 2.35 or later and what every GTK 3 desktop has. Each library's copyright file is in the bundle's `ffmpeg-kit/LICENSES/bundled/`.
* **Linux and Windows: a session the app holds can still be used after 10 newer ones start** ([#188](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/188)). As on Android, iOS and macOS since the betas, it can be started, queried and completed, and keeps its log lines, statistics and media information. Starting many sessions at once therefore runs every one of them.
* **iOS: the FFmpeg frameworks carry privacy manifests.** Each framework that reads file metadata (`stat` and similar calls) now has a `PrivacyInfo.xcprivacy` that declares it, as App Store Connect requires of a framework that uses these APIs.
* **The 8.1 line has ended.** Versions on FFmpeg 8.1 get no more releases. They have CVE-2026-135709, an out-of-bounds write in FFmpeg's Ogg muxer that FFmpeg 9.1 doesn't have.

## 2.0.0-beta.3

* **Completion callbacks are no longer lost when more than 10 sessions run at once** ([#188](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/188)). FFmpegKit keeps only the 10 newest sessions, and a session that dropped out of that history before it finished never called its completion callback. On Android, iOS, macOS and Windows each lost callback also raised an uncaught `getSession failed.` error. Now every session started asynchronously gets its completion callback once, with the session object the call returned and its start time filled in. After that the session's callbacks are released, so `getCompleteCallback()`, `getLogCallback()` and `getStatisticsCallback()` return null.
* **Android, iOS and macOS: a session the app holds can still be queried after 10 newer ones start** ([#188](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/188)). `getReturnCode()`, `getState()`, `getAllLogs()` and the other getters failed once the session left the history. Now the plugin keeps each session it creates for as long as the app holds the session object, and records its log lines and statistics after it leaves the history. Its native memory, logs included, lasts as long as that object. Linux and Windows aren't covered yet.
* **Linux and Windows: starting a session the history has already dropped now fails instead of doing nothing** ([#188](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/188)). When an app started many sessions at once, for example with `Future.wait`, a session that had left the 10-session history before it started never ran and never called back, although the call succeeded. Now `executeAsync` and the other execute calls fail with an error for such a session, so the app knows it didn't run.
* **Calls made during setup wait for it, and a failed setup runs again** ([#189](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/189)). On Android, a session started while setup was still running could miss its first log lines and statistics, and after a failed setup, log and statistics callbacks stayed silent for the rest of the app's life. A log level the app sets during setup is now kept; `getLogLevel()` returns the new level once `setLogLevel()` completes.
* **Fixed: `thereAreAsynchronousMessagesInTransmit()` threw `MissingPluginException` on every platform** ([#194](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/194)). It now returns `true` or `false`.
* **iOS, macOS, Linux and Windows: the FFmpeg download is checked against a pinned SHA-256.** Each package refuses any other file. With CocoaPods, a mirror that serves a different zip needs `FFMPEG_KIT_IOS_SHA256` or `FFMPEG_KIT_MACOS_SHA256`. Linux and Windows build folders from earlier versions download the libraries again.
* FFmpeg is unchanged: Android still uses `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.0-beta02`, and iOS, macOS, Linux and Windows the `9.1-beta.1-converter-gpl` release.

## 2.0.0-beta.2

* **Android: a failing log or statistics callback no longer crashes the app** ([#177](https://github.com/sk3llo/ffmpeg_kit_flutter/issues/177)). When memory ran low, or when an app's log or statistics callback threw an `Error`, FFmpegKit's callback thread took the whole app down. Now that one log line or statistics update is dropped and a warning goes to logcat.
* **Android: a smaller library.** `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.0-beta02` leaves out 32-bit x86, which Flutter can't build for, and the ARMv7 build without NEON, which FFmpegKit never loaded; it's 39% smaller. Flutter apps aren't affected. An app that uses the AAR directly on a 32-bit x86 device or emulator can stay on `3.0.0-beta01`.
* iOS, macOS, Linux and Windows are unchanged and still use the `9.1-beta.1-converter-gpl` release.

## 2.0.0-beta.1

* **FFmpeg 9.1, a new major version.** Every platform now ships FFmpeg n9.1 (was n8.1.3), with FFmpeg 9's multi-threaded `ffmpeg`. The Dart API is unchanged, but some commands behave differently: read [Migrating from 8.1](README.md#migrating-from-81) before upgrading. Android uses `com.antonkarpenko:ffmpeg-kit-converter-gpl:3.0.0-beta01`; the iOS, macOS, Linux and Windows binaries come from the `9.1-beta.1-converter-gpl` release.
* **HTTPS certificates are checked by default.** FFmpeg 9 verifies the server's certificate on every `https://` input and output. On iOS and macOS, FFmpegKit checks it against the system's trust store, including user- and MDM-installed certificates. Expired, self-signed and wrong-host certificates now fail; `-tls_verify 0` before an input's `-i` turns the check off for it.
* **Removed `ffmpeg` options:** `-vsync` (use `-fps_mode`), `-map_channel`, `-psnr`, `-top`, `-absf`, `-vbsf`, `-filter_script`, `-filter_complex_script`, `-qphist` and `-adrift_threshold`. `-copytb` is accepted but has no effect. The README lists their replacements.
* **Newer libraries:** GnuTLS 3.8.14, FreeType 2.15.0, HarfBuzz 15.2.0, OpenH264 2.7.0, snappy 1.3.1 and giflib 6.1.3, in the variants that include them.

## 1.0.0

* First release (#166). FFmpeg 8.1.3 with the encoders that converting between common audio and video formats needs: H.264 (x264), HEVC (x265), MP3 (LAME), Opus, Vorbis (libvorbis), VP8 and VP9 (libvpx) and WebP (libwebp), plus the dav1d AV1 decoder. Licensed GPL-3.0-or-later, like the other `-gpl` packages.
* The same Dart API as the other `ffmpeg_kit_flutter_new` packages, from the same source as `ffmpeg_kit_flutter_new` 5.0.0. Android API 24 and later (`com.antonkarpenko:ffmpeg-kit-converter-gpl:2.3.0`), iOS 15.0, macOS 11.0, Windows 10 (x86_64) and Linux (x86_64).
* Every download carries a `LICENSES/` folder whose `NOTICE.txt` lists FFmpeg, FFmpegKit and each library inside, with its version, licence and source. The iOS and macOS frameworks come with their dSYMs.
