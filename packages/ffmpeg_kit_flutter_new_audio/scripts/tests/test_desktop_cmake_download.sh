#!/bin/bash
#
# Regression test: the Windows and Linux builds must refuse a downloaded
# FFmpegKit bundle whose SHA-256 isn't the one the plugin pins, before they
# unpack anything.
#
#   scripts/tests/test_desktop_cmake_download.sh
#
# windows/CMakeLists.txt and linux/CMakeLists.txt download the bundle in the
# block that starts with
#   if(NOT "${FFMPEGKIT_HAVE}" STREQUAL "${FFMPEGKIT_WANT}")
# and check it against set(FFMPEGKIT_SHA256 ...). For each file the test takes
# everything from set(FFMPEGKIT_PACKAGE ...) to the end of that block, points
# FFMPEGKIT_DOWNLOAD_URL at a small archive laid out like the release's, and
# configures it as a normal project: a failed command stops `cmake -P` but not
# a configure, which goes on to the next line. With the pinned SHA-256 the
# configure must fail and name both SHA-256s, and leave nothing unpacked, no
# marker and no archive.
#
# Self-check: the same build folder, with the pin replaced by the archive's own
# SHA-256, must then unpack it and write the marker. Otherwise the test could
# not tell a refused download from a block that never unpacks anything.
#
# A build folder whose marker an older plugin wrote, without the pin, or that
# names another pin, must be fetched and checked again: the archive is refused
# and the bundle unpacked there is removed. With the marker this plugin writes,
# the bundle is kept without a download.
#
# Needs CMake 3.13 or later.
#
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
CMAKE="${CMAKE:-cmake}"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/test-desktop-download.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

FAILURES=0
pass() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; FAILURES=$((FAILURES + 1)); }
indent() { sed 's/^/      /'; }

# project <CMakeLists.txt> <dir>: a project of the file's native-bundle section
# that includes <dir>/before-download.cmake just before the download block.
project() {
  mkdir -p "$2"
  {
    echo 'cmake_minimum_required(VERSION 3.13)'
    echo 'project(download NONE)'
    echo 'set(FFMPEGKIT_ARCH "x86_64")'
    echo 'set(FFMPEGKIT_PREBUILT_DIR "${CMAKE_CURRENT_BINARY_DIR}/ffmpeg-kit")'
    awk '
      /^set\(FFMPEGKIT_PACKAGE / { on = 1 }
      on && /^if\(NOT "\$\{FFMPEGKIT_HAVE\}" STREQUAL "\$\{FFMPEGKIT_WANT\}"\)$/ {
        print "include(\"${CMAKE_CURRENT_SOURCE_DIR}/before-download.cmake\")"
        block = 1
      }
      on { print }
      block && /^endif\(\)$/ { exit }
    ' "$1"
  } > "$2/CMakeLists.txt"
}

for PLAT in windows linux; do
  FILE="$ROOT/$PLAT/CMakeLists.txt"
  PIN="$(sed -n 's/^set(FFMPEGKIT_SHA256 "\([0-9a-f]\{64\}\)")$/\1/p' "$FILE")"
  if [ -z "$PIN" ]; then
    fail "$PLAT: no set(FFMPEGKIT_SHA256 \"<sha256>\") in $PLAT/CMakeLists.txt"
    continue
  fi

  P="$WORK/$PLAT"
  mkdir -p "$P/archive"
  if [ "$PLAT" = "linux" ]; then
    mkdir -p "$P/archive/ffmpeg-kit/lib" && echo test > "$P/archive/ffmpeg-kit/lib/libffmpegkit.so"
    ARCHIVE="$P/bundle.tar.gz"
    (cd "$P/archive" && "$CMAKE" -E tar czf "$ARCHIVE" ffmpeg-kit)
    UNPACKED="ffmpeg-kit/ffmpeg-kit/lib/libffmpegkit.so" MARKER="ffmpeg-kit/.ffmpegkit_variant"
  else
    mkdir -p "$P/archive/bin" && echo test > "$P/archive/bin/libffmpegkit.dll"
    ARCHIVE="$P/bundle.zip"
    (cd "$P/archive" && "$CMAKE" -E tar cf "$ARCHIVE" --format=zip bin)
    UNPACKED="ffmpeg-kit/bin/libffmpegkit.dll" MARKER="ffmpeg-kit/bin/.ffmpegkit_variant"
  fi
  SHA="$("$CMAKE" -E sha256sum "$ARCHIVE" | awk '{print $1}')"
  B="$P/build"
  project "$FILE" "$P/src"

  # The archive against the pinned SHA-256.
  printf 'set(FFMPEGKIT_DOWNLOAD_URL "file://%s")\n' "$ARCHIVE" > "$P/src/before-download.cmake"
  WANT="HASH mismatch: expected: $PIN actual: $SHA"
  if "$CMAKE" -S "$P/src" -B "$B" > "$P/refused.log" 2>&1; then
    fail "$PLAT: the configure accepted an archive with another SHA-256"
  elif ! tr '\n' ' ' < "$P/refused.log" | tr -s ' ' | grep -qF "$WANT"; then
    fail "$PLAT: the configure failed, but not with \"$WANT\""
    tail -20 "$P/refused.log" | indent
  elif [ -e "$B/$UNPACKED" ] || [ -e "$B/$MARKER" ]; then
    fail "$PLAT: the refused archive was unpacked or recorded as installed"
  elif [ -n "$(find "$B/ffmpeg-kit" -maxdepth 1 \( -name '*.zip' -o -name '*.tar.gz' \))" ]; then
    fail "$PLAT: the refused archive was left in the build folder"
  else
    pass "$PLAT: an archive with another SHA-256 than the pinned one is refused, and nothing is installed"
  fi

  # Self-check: the same build folder with the archive's own SHA-256 pinned.
  printf 'set(FFMPEGKIT_DOWNLOAD_URL "file://%s")\nset(FFMPEGKIT_SHA256 "%s")\n' "$ARCHIVE" "$SHA" \
    > "$P/src/before-download.cmake"
  if "$CMAKE" -S "$P/src" -B "$B" > "$P/accepted.log" 2>&1 && [ -f "$B/$UNPACKED" ] && [ -f "$B/$MARKER" ]; then
    pass "$PLAT: with its own SHA-256 pinned, the same build folder unpacks the archive"
  else
    fail "$PLAT: with its own SHA-256 pinned, the archive wasn't unpacked, so this test can't see a refusal"
    tail -20 "$P/accepted.log" | indent
  fi

  # The marker as this plugin writes it, one without the pin, and one with another.
  for MARK in kept "no pin" "another pin"; do
    printf 'set(FFMPEGKIT_DOWNLOAD_URL "file://%s")\nset(FFMPEGKIT_SHA256 "%s")\n' "$ARCHIVE" "$SHA" \
      > "$P/src/before-download.cmake"
    if ! "$CMAKE" -S "$P/src" -B "$B" > "$P/install.log" 2>&1 || [ ! -f "$B/$UNPACKED" ] ||
      ! grep -q " sha256=$PIN " "$B/$MARKER"; then
      fail "$PLAT ($MARK): the archive wasn't installed with sha256=$PIN in the marker"
      tail -20 "$P/install.log" | indent
      continue
    fi
    case "$MARK" in
      "no pin") sed "s/ sha256=$PIN / /" "$B/$MARKER" > "$P/marker" ;;
      "another pin") sed "s/ sha256=$PIN / sha256=$(printf '%064d' 0) /" "$B/$MARKER" > "$P/marker" ;;
      *) cp "$B/$MARKER" "$P/marker" ;;
    esac
    cp "$P/marker" "$B/$MARKER"
    printf 'set(FFMPEGKIT_DOWNLOAD_URL "file://%s")\n' "$ARCHIVE" > "$P/src/before-download.cmake"
    if [ "$MARK" = kept ]; then
      if "$CMAKE" -S "$P/src" -B "$B" > "$P/kept.log" 2>&1 && [ -f "$B/$UNPACKED" ]; then
        pass "$PLAT: with the marker this plugin writes, the bundle is kept without a download"
      else
        fail "$PLAT: with the marker this plugin writes, the bundle wasn't kept"
        tail -20 "$P/kept.log" | indent
      fi
    elif "$CMAKE" -S "$P/src" -B "$B" > "$P/refetch.log" 2>&1; then
      fail "$PLAT: a bundle with a marker with $MARK was kept, unchecked"
    elif ! tr '\n' ' ' < "$P/refetch.log" | tr -s ' ' | grep -qF "$WANT"; then
      fail "$PLAT: with a marker with $MARK, the configure failed, but not with \"$WANT\""
      tail -20 "$P/refetch.log" | indent
    elif [ -e "$B/$UNPACKED" ]; then
      fail "$PLAT: with a marker with $MARK, the bundle was refused but not removed"
    else
      pass "$PLAT: a bundle with a marker with $MARK is fetched and checked again"
    fi
  done
done

echo
if [ "$FAILURES" -eq 0 ]; then
  echo "PASS"
else
  echo "FAILED: $FAILURES check(s)"
  exit 1
fi
