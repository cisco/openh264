cmake_minimum_required(VERSION 3.20)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
project(OpenH264IOSConsumer LANGUAGES C CXX)
# Each test tree uses one SDK; keep generated CTest paths independent of Xcode variables.
set_property(GLOBAL PROPERTY XCODE_EMIT_EFFECTIVE_PLATFORM_NAME OFF)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "iOS")
  message(FATAL_ERROR "This consumer harness requires an iOS device or simulator SDK.")
endif()
find_package(OpenH264 2.7.0 EXACT CONFIG REQUIRED)
enable_testing()

set(apps)
foreach(kind IN ITEMS static shared)
  add_executable(consumer_cpp_${kind} MACOSX_BUNDLE ../codec_smoke.cpp)
  target_compile_features(consumer_cpp_${kind} PRIVATE cxx_std_17)
  add_executable(consumer_c_${kind} MACOSX_BUNDLE ../consumer/api_smoke.c)
  set_target_properties(consumer_c_${kind} PROPERTIES LINKER_LANGUAGE C)
  foreach(language IN ITEMS c cpp)
    set(target consumer_${language}_${kind})
    target_link_libraries(${target} PRIVATE OpenH264::${kind})
    set_target_properties(${target} PROPERTIES
      MACOSX_BUNDLE_GUI_IDENTIFIER "org.openh264.ci.${language}-${kind}"
      MACOSX_BUNDLE_BUNDLE_VERSION 1.0
      MACOSX_BUNDLE_SHORT_VERSION_STRING 1.0
      XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED NO
      BUILD_WITH_INSTALL_RPATH TRUE
      INSTALL_RPATH "@executable_path/Frameworks"
    )
    if(kind STREQUAL "shared")
      add_custom_command(TARGET ${target} POST_BUILD
        COMMAND "${CMAKE_COMMAND}" -E make_directory "$<TARGET_BUNDLE_DIR:${target}>/Frameworks"
        COMMAND "${CMAKE_COMMAND}" -E copy_directory
          "$<TARGET_FILE_DIR:OpenH264::shared>"
          "$<TARGET_BUNDLE_DIR:${target}>/Frameworks/openh264.framework"
        VERBATIM
      )
    endif()
    string(APPEND apps "$<TARGET_BUNDLE_DIR:${target}>\n")
  endforeach()
endforeach()
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/$<CONFIG>/apps.txt" CONTENT "${apps}")
add_test(NAME ios_library_artifacts
  COMMAND "${CMAKE_COMMAND}"
    "-DARCH=${CMAKE_OSX_ARCHITECTURES}" "-DSDK=${CMAKE_OSX_SYSROOT}"
    "-DFRAMEWORK=$<TARGET_FILE:OpenH264::shared>"
    "-DSTATIC=$<TARGET_FILE:OpenH264::static>"
    "-DC_SHARED=$<TARGET_FILE:consumer_c_shared>"
    "-DCPP_SHARED=$<TARGET_FILE:consumer_cpp_shared>"
    "-DC_STATIC=$<TARGET_FILE:consumer_c_static>"
    "-DCPP_STATIC=$<TARGET_FILE:consumer_cpp_static>"
    "-DCONSOLE_PREFIX=${OPENH264_IOS_CONSOLE_PREFIX}"
    -P "${CMAKE_CURRENT_SOURCE_DIR}/artifacts.cmake"
)
