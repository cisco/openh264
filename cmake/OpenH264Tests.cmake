if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/gtest/CMakeLists.txt")
  if(MSVC)
    set(gtest_force_shared_crt ON)
  endif()
  add_subdirectory(gtest "${CMAKE_CURRENT_BINARY_DIR}/gtest" EXCLUDE_FROM_ALL)
else()
  find_package(GTest 1.15.2 QUIET)
  if(NOT GTest_FOUND)
    message(FATAL_ERROR
      "OpenH264 unit tests require GoogleTest. Run 'make gtest-bootstrap' in the "
      "source directory, clone GoogleTest v1.15.2 into 'gtest', or set GTest_DIR to an installed package."
    )
  endif()
endif()

add_library(openh264_ut_api OBJECT
  test/api/BaseDecoderTest.cpp
  test/api/BaseEncoderTest.cpp
  test/api/BaseThreadDecoderTest.cpp
  test/api/cpp_interface_test.cpp
  test/api/DataGenerator.cpp
  test/api/decode_api_test.cpp
  test/api/decode_encode_test.cpp
  test/api/decoder_ec_test.cpp
  test/api/decoder_test.cpp
  test/api/encode_decode_api_test.cpp
  test/api/encode_options_test.cpp
  test/api/encoder_test.cpp
  test/api/ltr_test.cpp
  test/api/thread_decoder_test.cpp
  test/api/c_interface_test.c
  test/api/sha1.c
)

add_library(openh264_ut_common OBJECT
  test/common/CWelsListTest.cpp
  test/common/ExpandPicture.cpp
  test/common/WelsThreadPoolTest.cpp
  test/common/WelsTaskListTest.cpp
)

add_library(openh264_ut_decoder OBJECT
  test/decoder/DecUT_Deblock.cpp
  test/decoder/DecUT_DeblockCommon.cpp
  test/decoder/DecUT_DecExt.cpp
  test/decoder/DecUT_ErrorConcealment.cpp
  test/decoder/DecUT_IdctResAddPred.cpp
  test/decoder/DecUT_IntraPrediction.cpp
  test/decoder/DecUT_ManageRef.cpp
  test/decoder/DecUT_ParseSyntax.cpp
  test/decoder/DecUT_PredMv.cpp
)
target_include_directories(openh264_ut_decoder PRIVATE
  codec/decoder/core/inc
  codec/decoder/plus/inc
)

add_library(openh264_ut_encoder OBJECT
  test/encoder/EncUT_Cavlc.cpp
  test/encoder/EncUT_DecodeMbAux.cpp
  test/encoder/EncUT_EncoderExt.cpp
  test/encoder/EncUT_EncoderMb.cpp
  test/encoder/EncUT_EncoderMbAux.cpp
  test/encoder/EncUT_EncoderTaskManagement.cpp
  test/encoder/EncUT_ExpGolomb.cpp
  test/encoder/EncUT_GetIntraPredictor.cpp
  test/encoder/EncUT_InterfaceTest.cpp
  test/encoder/EncUT_MBCopy.cpp
  test/encoder/EncUT_MemoryAlloc.cpp
  test/encoder/EncUT_MemoryZero.cpp
  test/encoder/EncUT_MotionCompensation.cpp
  test/encoder/EncUT_MotionEstimate.cpp
  test/encoder/EncUT_ParameterSetStrategy.cpp
  test/encoder/EncUT_Reconstruct.cpp
  test/encoder/EncUT_Sample.cpp
  test/encoder/EncUT_SliceBufferReallocate.cpp
  test/encoder/EncUT_SVC_me.cpp
)
target_include_directories(openh264_ut_encoder PRIVATE
  codec/encoder/core/inc
  codec/encoder/plus/inc
  codec/processing/interface
)

add_library(openh264_ut_processing OBJECT
  test/processing/ProcessUT_AdaptiveQuantization.cpp
  test/processing/ProcessUT_DownSample.cpp
  test/processing/ProcessUT_ScrollDetection.cpp
  test/processing/ProcessUT_VaaCalc.cpp
)
target_include_directories(openh264_ut_processing PRIVATE
  codec/processing/interface
  codec/processing/src/common
  codec/processing/src/adaptivequantization
  codec/processing/src/downsample
  codec/processing/src/scrolldetection
  codec/processing/src/vaacalc
)

set(openh264_unit_sources test/api/simple_test.cpp)
foreach(group IN ITEMS api common decoder encoder processing)
  openh264_configure_target(openh264_ut_${group})
  target_include_directories(openh264_ut_${group} PRIVATE test)
  target_link_libraries(openh264_ut_${group} PRIVATE GTest::gtest)
  if(MSVC)
    target_compile_definitions(openh264_ut_${group} PRIVATE _CRT_SECURE_NO_WARNINGS)
  endif()
  list(APPEND openh264_unit_sources "$<TARGET_OBJECTS:openh264_ut_${group}>")
endforeach()

include(GoogleTest)
set(openh264_ut_linkages static)
if(ANDROID)
  list(APPEND openh264_ut_linkages shared)
endif()
foreach(kind IN LISTS openh264_ut_linkages)
  if(kind STREQUAL "shared")
    set(target codec_unittest_shared)
    set(prefix "openh264.shared.")
  else()
    set(target codec_unittest)
    set(prefix "openh264.")
  endif()
  add_executable(${target} ${openh264_unit_sources})
  openh264_configure_target(${target})
  target_link_libraries(${target} PRIVATE OpenH264::${kind} GTest::gtest)
  set_target_properties(${target} PROPERTIES
    XCODE_GENERATE_SCHEME TRUE
    XCODE_SCHEME_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    VS_DEBUGGER_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
  )
  gtest_discover_tests(${target}
    DISCOVERY_MODE PRE_TEST
    NO_PRETTY_VALUES
    WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    TEST_PREFIX "${prefix}"
    PROPERTIES LABELS "unit"
  )
endforeach()
