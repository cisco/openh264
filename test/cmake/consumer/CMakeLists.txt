cmake_minimum_required(VERSION 3.20)
project(OpenH264InstalledConsumer LANGUAGES C CXX)

find_package(OpenH264 2.7.0 EXACT CONFIG REQUIRED)
enable_testing()

foreach(kind IN ITEMS static shared)
  add_executable(consumer_cpp_${kind} ../codec_smoke.cpp)
  target_compile_features(consumer_cpp_${kind} PRIVATE cxx_std_17)
  target_link_libraries(consumer_cpp_${kind} PRIVATE OpenH264::${kind})
  add_test(NAME consumer_cpp_${kind} COMMAND consumer_cpp_${kind})

  add_executable(consumer_c_${kind} api_smoke.c)
  set_target_properties(consumer_c_${kind} PROPERTIES LINKER_LANGUAGE C)
  target_link_libraries(consumer_c_${kind} PRIVATE OpenH264::${kind})
  add_test(NAME consumer_c_${kind} COMMAND consumer_c_${kind})
endforeach()

if(WIN32)
  foreach(language IN ITEMS c cpp)
    add_custom_command(TARGET consumer_${language}_shared POST_BUILD
      COMMAND "${CMAKE_COMMAND}" -E copy_if_different
        "$<TARGET_FILE:OpenH264::shared>" "$<TARGET_FILE_DIR:consumer_${language}_shared>"
      VERBATIM
    )
  endforeach()
  get_filename_component(linker_dir "${CMAKE_LINKER}" DIRECTORY)
  find_program(OPENH264_DUMPBIN NAMES dumpbin HINTS "${linker_dir}" REQUIRED)
  if(CMAKE_VS_PLATFORM_NAME)
    set(expected_arch "${CMAKE_VS_PLATFORM_NAME}")
  else()
    set(expected_arch "${MSVC_CXX_ARCHITECTURE_ID}")
  endif()
  add_test(NAME windows_library_artifacts
    COMMAND "${CMAKE_COMMAND}"
      "-DDUMPBIN=${OPENH264_DUMPBIN}"
      "-DARCH=${expected_arch}"
      "-DDLL=$<TARGET_FILE:OpenH264::shared>"
      "-DIMPLIB=$<TARGET_LINKER_FILE:OpenH264::shared>"
      "-DSTATIC=$<TARGET_FILE:OpenH264::static>"
      "-DC_SHARED=$<TARGET_FILE:consumer_c_shared>"
      "-DCPP_SHARED=$<TARGET_FILE:consumer_cpp_shared>"
      "-DC_STATIC=$<TARGET_FILE:consumer_c_static>"
      "-DCPP_STATIC=$<TARGET_FILE:consumer_cpp_static>"
      -P "${CMAKE_CURRENT_SOURCE_DIR}/windows_artifacts.cmake"
  )
elseif(APPLE)
  find_program(OPENH264_XCRUN NAMES xcrun REQUIRED)
  set(expected_arch "${CMAKE_OSX_ARCHITECTURES}")
  if(NOT expected_arch)
    set(expected_arch "${CMAKE_SYSTEM_PROCESSOR}")
  endif()
  add_test(NAME macos_library_artifacts
    COMMAND "${CMAKE_COMMAND}"
      "-DXCRUN=${OPENH264_XCRUN}"
      "-DARCH=${expected_arch}"
      "-DDYLIB=$<TARGET_FILE:OpenH264::shared>"
      "-DSTATIC=$<TARGET_FILE:OpenH264::static>"
      "-DC_SHARED=$<TARGET_FILE:consumer_c_shared>"
      "-DCPP_SHARED=$<TARGET_FILE:consumer_cpp_shared>"
      "-DC_STATIC=$<TARGET_FILE:consumer_c_static>"
      "-DCPP_STATIC=$<TARGET_FILE:consumer_cpp_static>"
      -P "${CMAKE_CURRENT_SOURCE_DIR}/macos_artifacts.cmake"
  )
endif()
