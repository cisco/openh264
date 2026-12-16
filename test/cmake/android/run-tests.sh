#!/bin/sh
set -eu

cd "$(dirname "$0")"
export LD_LIBRARY_PATH="$PWD/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
unset GTEST_TOTAL_SHARDS GTEST_SHARD_INDEX

for mode in static shared; do
  suffix=""
  if [ "$mode" = shared ]; then suffix="_shared"; fi
  for program in "openh264_${mode}_smoke" "codec_unittest${suffix}" \
      "h264enc${suffix}" "h264dec${suffix}"; do
    if [ ! -f "bin/$program" ]; then
      echo "Missing Android test program: bin/$program" >&2
      exit 1
    fi
    chmod +x "bin/$program"
  done

  echo "Running Android $mode smoke and the full enabled upstream UT suite"
  "$@" "bin/openh264_${mode}_smoke"
  "$@" "bin/codec_unittest${suffix}" --seed=12345 '--gtest_filter=*' \
    --gtest_repeat=1 "--gtest_output=xml:ut-$mode.xml"
  if ! grep -Eq '<testsuites tests="[1-9][0-9]*"' "ut-$mode.xml"; then
    echo "Missing or empty GoogleTest report: ut-$mode.xml" >&2
    exit 1
  fi

  echo "Running Android $mode upstream console round trip"
  rm -f "console-$mode.264" "console-$mode.yuv"
  "$@" "bin/h264enc${suffix}" -org res/CiscoVT2people_160x96_6fps.yuv \
    -bf "console-$mode.264" -sw 160 -sh 96 -numl 1 -dw 0 160 -dh 0 96 \
    -frin 6 -frout 0 6 -numtl 1 -frms 4 -rc -1 -threadIdc 1
  if [ ! -s "console-$mode.264" ]; then
    echo "The $mode encoder produced no bitstream" >&2
    exit 1
  fi
  "$@" "bin/h264dec${suffix}" "console-$mode.264" "console-$mode.yuv"
  if [ ! -f "console-$mode.yuv" ] || [ "$(wc -c < "console-$mode.yuv")" -ne 92160 ]; then
    echo "The $mode decoder did not produce four 160x96 I420 frames (92160 bytes)" >&2
    exit 1
  fi
  rm -f "console-$mode.264" "console-$mode.yuv"
  echo "Android $mode: full UT, smoke, and original console round trip passed."
done
