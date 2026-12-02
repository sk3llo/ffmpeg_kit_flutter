#!/usr/bin/env bash
#
# Makes the inputs of the example's check tests (example/integration_test/checks_test.dart) in
# packages/ffmpeg_kit_flutter_new/example/integration_test/media/, and copies Roboto with its
# licence from the Flutter SDK into .../integration_test/fonts/. tool/generate.dart copies both
# into the other packages.
#
#   tool/make_test_media.sh
#
# Needs an ffmpeg with libsvtav1, libx264, libx265 and libvpx (Homebrew's has them) and flutter on
# PATH. The files are small (256x144, a few seconds) and committed, so the checks don't depend on
# this machine; rerun it only to change the media. The checks look at codecs, containers and side
# data, not at pixel values, so any ffmpeg version makes valid inputs.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../packages/ffmpeg_kit_flutter_new" && pwd)"
OUT="$ROOT/example/integration_test/media"
FONTS="$ROOT/example/integration_test/fonts"
mkdir -p "$OUT" "$FONTS"

ff() { SVT_LOG=1 ffmpeg -hide_banner -loglevel error -y "$@"; }
VIDEO=(-f lavfi -i "testsrc2=size=256x144:rate=30:duration=2")
COMMON=(-map_metadata -1 -fflags +bitexact -flags:v +bitexact -flags:a +bitexact)

ff -f lavfi -i "sine=frequency=440:duration=4:sample_rate=48000" -ac 2 -c:a pcm_s16le \
  "${COMMON[@]}" "$OUT/audio.wav"
ff -f lavfi -i "testsrc2=size=256x144:rate=30" -frames:v 10 -pix_fmt yuv420p -c:v rawvideo \
  "${COMMON[@]}" "$OUT/src.nut"
# Video and audio, so media information has two streams to list.
ff "${VIDEO[@]}" -f lavfi -i "sine=frequency=880:duration=2" -c:v libx264 -preset veryfast \
  -pix_fmt yuv420p -c:a aac -b:a 64k -shortest "${COMMON[@]}" "$OUT/h264.mp4"
ff "${VIDEO[@]}" -c:v libx265 -preset ultrafast -tag:v hvc1 -pix_fmt yuv420p \
  -x265-params log-level=error "${COMMON[@]}" "$OUT/hevc.mp4"
ff "${VIDEO[@]}" -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -b:v 200k "${COMMON[@]}" "$OUT/vp9.webm"
ff "${VIDEO[@]}" -c:v libsvtav1 -preset 12 -pix_fmt yuv420p "${COMMON[@]}" "$OUT/av1.mkv"
# A display matrix rotating by 90 degrees, as phones record portrait video.
ff -display_rotation 90 -i "$OUT/h264.mp4" -c copy "${COMMON[@]}" "$OUT/rotated_90.mp4"

cat >"$OUT/subs.ass" <<'EOF'
[Script Info]
ScriptType: v4.00+
PlayResX: 256
PlayResY: 144

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Roboto,16,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,1,0,2,10,10,10,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
Dialogue: 0,0:00:00.00,0:00:02.00,Default,,0,0,0,,FFmpegKit subtitles
EOF
# Windows-1252 text (é è û), which the srt demuxer must read without a charset hint.
printf '1\r\n00:00:00,000 --> 00:00:02,000\r\nCaf\xe9 cr\xe8me br\xfbl\xe9e\r\n\r\n' >"$OUT/cp1252.srt"

SDK_FONTS="$(dirname "$(command -v flutter)")/cache/artifacts/material_fonts"
cp "$SDK_FONTS/Roboto-Regular.ttf" "$FONTS/Roboto-Regular.ttf"
cp "$SDK_FONTS/Roboto_LICENSE.txt" "$FONTS/Roboto_LICENSE.txt"

ls -l "$OUT" "$FONTS"
