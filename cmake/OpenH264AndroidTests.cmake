set(openh264_android_bundle "${CMAKE_CURRENT_BINARY_DIR}/android-tests/$<CONFIG>")
add_custom_target(android_test_bundle
  COMMAND "${CMAKE_COMMAND}" -E make_directory
    "${openh264_android_bundle}/bin" "${openh264_android_bundle}/lib"
  COMMAND "${CMAKE_COMMAND}" -E rm -f "${openh264_android_bundle}/lib/libc++_shared.so"
  COMMAND "${CMAKE_COMMAND}" -E copy_if_different
    "$<TARGET_FILE:h264enc>" "$<TARGET_FILE:h264dec>"
    "$<TARGET_FILE:h264enc_shared>" "$<TARGET_FILE:h264dec_shared>"
    "$<TARGET_FILE:codec_unittest>" "$<TARGET_FILE:codec_unittest_shared>"
    "$<TARGET_FILE:openh264_static_smoke>" "$<TARGET_FILE:openh264_shared_smoke>"
    "${openh264_android_bundle}/bin"
  COMMAND "${CMAKE_COMMAND}" -E copy_if_different
    "$<TARGET_FILE:openh264_shared>" "${openh264_android_bundle}/lib"
  COMMAND "${CMAKE_COMMAND}" -E copy_directory
    "${CMAKE_CURRENT_SOURCE_DIR}/res" "${openh264_android_bundle}/res"
  COMMAND "${CMAKE_COMMAND}" -E copy_if_different
    "${CMAKE_CURRENT_SOURCE_DIR}/test/cmake/android/run-tests.sh" "${openh264_android_bundle}"
  DEPENDS h264enc h264dec h264enc_shared h264dec_shared codec_unittest
    codec_unittest_shared openh264_static_smoke openh264_shared_smoke
  VERBATIM
)
if(CMAKE_ANDROID_STL_TYPE STREQUAL "c++_shared")
  find_library(OPENH264_ANDROID_LIBCXX_SHARED NAMES c++_shared REQUIRED)
  add_custom_command(TARGET android_test_bundle POST_BUILD
    COMMAND "${CMAKE_COMMAND}" -E copy_if_different
      "${OPENH264_ANDROID_LIBCXX_SHARED}" "${openh264_android_bundle}/lib"
    VERBATIM
  )
endif()
