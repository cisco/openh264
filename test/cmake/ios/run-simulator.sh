#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 || ! -f "$1" ]]; then
  echo "Usage: bash run-simulator.sh <generated apps.txt> [installed console prefix]" >&2
  exit 2
fi
console_prefix="${2:-}"
if [[ $# == 2 ]]; then
  if [[ ! -d "$console_prefix" ]]; then
    echo "Console installation prefix does not exist: $console_prefix" >&2
    exit 2
  fi
  console_prefix="$(cd "$console_prefix" && pwd)"
  for target in h264enc h264dec; do
    if [[ ! -f "$console_prefix/bin/$target.app/$target" ]]; then
      echo "Missing installed console: $console_prefix/bin/$target.app/$target" >&2
      exit 2
    fi
  done
fi
runtime="$(xcrun simctl list runtimes --json | node -e '
let input = "";
process.stdin.on("data", data => input += data);
process.stdin.on("end", () => {
  const candidates = JSON.parse(input).runtimes.filter(runtime =>
    runtime.isAvailable && /^com\.apple\.CoreSimulator\.SimRuntime\.iOS-\d+-\d+(?:-\d+)?$/.test(runtime.identifier));
  candidates.sort((a, b) => b.version.localeCompare(a.version, undefined, {numeric: true}));
  const requested = process.env.OPENH264_IOS_RUNTIME;
  const runtime = requested ? candidates.find(runtime => runtime.identifier === requested) : candidates[0];
  if (!runtime) {
    console.error(requested ? "Requested iOS simulator runtime is not available: " + requested : "No available iOS simulator runtime.");
    process.exit(1);
  }
  console.log(runtime.identifier);
});')"
console_output=""
udid="$(xcrun simctl create OpenH264-CMake-Validation com.apple.CoreSimulator.SimDeviceType.iPhone-16 "$runtime")"
cleanup() {
  xcrun simctl shutdown "$udid" || echo "Could not shut down validation simulator $udid" >&2
  xcrun simctl delete "$udid" || echo "Could not delete validation simulator $udid" >&2
  if [[ -n "$console_output" ]]; then
    rm -f "$console_output/console.264" "$console_output/console.yuv"
    rmdir "$console_output"
  fi
}
trap cleanup EXIT
xcrun simctl boot "$udid"
xcrun simctl bootstatus "$udid" -b
count=0
while IFS= read -r app; do
  [[ -n "$app" ]] || continue
  if [[ -d "$app/Frameworks/openh264.framework" ]]; then
    codesign --force --sign - --timestamp=none "$app/Frameworks/openh264.framework"
  fi
  codesign --force --sign - --timestamp=none "$app"
  executable="$(/usr/bin/plutil -extract CFBundleExecutable raw -o - "$app/Info.plist")"
  echo "Running $executable on $runtime"
  xcrun simctl spawn "$udid" "$app/$executable"
  count=$((count + 1))
done < "$1"
if [[ "$count" != 4 ]]; then
  echo "Expected four installed-library consumers, ran $count" >&2
  exit 1
fi
if [[ -n "$console_prefix" ]]; then
  for target in h264enc h264dec; do
    codesign --force --sign - --timestamp=none "$console_prefix/bin/$target.app"
  done
  source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
  console_output="$(mktemp -d "${TMPDIR:-/tmp}/openh264-ios-console.XXXXXX")"
  echo "Running upstream h264enc/h264dec on $runtime"
  cmake "-DENCODER=$console_prefix/bin/h264enc.app/h264enc" \
    "-DDECODER=$console_prefix/bin/h264dec.app/h264dec" \
    "-DINPUT=$source_dir/res/CiscoVT2people_160x96_6fps.yuv" \
    "-DOUTPUT_DIR=$console_output" \
    "-DEMULATOR=$(command -v xcrun);simctl;spawn;$udid" \
    -P "$source_dir/test/cmake/console_roundtrip.cmake"
fi
