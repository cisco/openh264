#!/bin/bash
set -euo pipefail

: "${ABI:?Set the Android ABI}"
: "${RUNTIME_IMAGE:?Set the pinned Android runtime image}"
: "${RUNNER_TEMP:?Set the CI temporary directory}"
if [[ $# == 0 || ! -f "$1" ]]; then
  echo "Usage: run-container.sh <Android executable relative to the test bundle> [arguments...]" >&2
  exit 2
fi

runner=()
case "$ABI" in
  arm64-v8a)
    if [[ "$(uname -m)" != aarch64 ]]; then
      echo "ARM64 Android tests require a native ARM64 Linux runner" >&2
      exit 1
    fi
    ;;
  x86|x86_64)
    if [[ "$(uname -m)" != x86_64 ]]; then
      echo "Intel Android tests require a native x86_64 Linux runner" >&2
      exit 1
    fi
    ;;
  armeabi-v7a)
    runner=(qemu-arm -cpu cortex-a15)
    ;;
  *)
    echo "Unsupported Android ABI: $ABI" >&2
    exit 2
    ;;
esac

# The image's build tools are amd64, but its /system linker and Bionic match the target ABI.
# Invoke only the target ELF on native runners; no foreign-architecture shell is executed.
exec docker run --rm --platform linux/amd64 --network none --cap-drop ALL \
  --security-opt no-new-privileges --security-opt "seccomp=$RUNNER_TEMP/android-seccomp.json" \
  --user "$(id -u):$(id -g)" -v "$PWD:/work" -w /work -e LD_LIBRARY_PATH=/work/lib \
  "$RUNTIME_IMAGE" "${runner[@]}" "$@"
