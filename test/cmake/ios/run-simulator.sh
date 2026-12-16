#!/bin/bash
set -euo pipefail

if [[ $# != 1 || ! -f "$1" ]]; then
  echo "Usage: bash run-simulator.sh <generated apps.txt>" >&2
  exit 2
fi
runtime="$(xcrun simctl list runtimes --json | node -e '
let input = "";
process.stdin.on("data", data => input += data);
process.stdin.on("end", () => {
  const candidates = JSON.parse(input).runtimes.filter(runtime =>
    runtime.isAvailable && /^com\.apple\.CoreSimulator\.SimRuntime\.iOS-\d+-\d+(?:-\d+)?$/.test(runtime.identifier));
  candidates.sort((a, b) => b.version.localeCompare(a.version, undefined, {numeric: true}));
  if (!candidates.length) { console.error("No available iOS simulator runtime."); process.exit(1); }
  console.log(candidates[0].identifier);
});')"
udid="$(xcrun simctl create OpenH264-CMake-Validation com.apple.CoreSimulator.SimDeviceType.iPhone-16 "$runtime")"
cleanup() {
  xcrun simctl shutdown "$udid" || echo "Could not shut down validation simulator $udid" >&2
  xcrun simctl delete "$udid" || echo "Could not delete validation simulator $udid" >&2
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
