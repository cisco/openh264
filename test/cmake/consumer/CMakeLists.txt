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
  if(ANDROID AND kind STREQUAL "static" AND CMAKE_ANDROID_STL_TYPE STREQUAL "c++_static")
    # The NDK's -static-libstdc++ is honored by clang++, not the C driver.
    set_target_properties(consumer_c_${kind} PROPERTIES LINKER_LANGUAGE CXX)
  else()
    set_target_properties(consumer_c_${kind} PROPERTIES LINKER_LANGUAGE C)
  endif()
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
  if(MINGW)
    if(NOT CMAKE_OBJDUMP OR NOT CMAKE_NM)
      message(FATAL_ERROR "MinGW installed-consumer tests require the toolchain's objdump and nm.")
    endif()
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
      set(expected_arch x64)
    else()
      set(expected_arch x86)
    endif()
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(OPENH264_PC_SHARED REQUIRED IMPORTED_TARGET openh264)
    pkg_check_modules(OPENH264_PC_STATIC REQUIRED openh264-static)
    add_executable(consumer_pc_shared api_smoke.c)
    target_link_libraries(consumer_pc_shared PRIVATE PkgConfig::OPENH264_PC_SHARED)
    add_executable(consumer_pc_static api_smoke.c)
    target_include_directories(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_INCLUDE_DIRS})
    target_compile_options(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_CFLAGS_OTHER})
    target_link_directories(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_STATIC_LIBRARY_DIRS})
    target_link_options(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_STATIC_LDFLAGS_OTHER})
    target_link_libraries(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_STATIC_LIBRARIES})
    foreach(kind IN ITEMS static shared)
      add_test(NAME consumer_pc_${kind} COMMAND consumer_pc_${kind})
    endforeach()
    add_custom_command(TARGET consumer_pc_shared POST_BUILD
      COMMAND "${CMAKE_COMMAND}" -E copy_if_different
        "$<TARGET_FILE:OpenH264::shared>" "$<TARGET_FILE_DIR:consumer_pc_shared>"
      VERBATIM
    )
    add_test(NAME mingw_library_artifacts
      COMMAND "${CMAKE_COMMAND}"
        "-DOBJDUMP=${CMAKE_OBJDUMP}"
        "-DNM=${CMAKE_NM}"
        "-DARCH=${expected_arch}"
        "-DDLL=$<TARGET_FILE:OpenH264::shared>"
        "-DIMPLIB=$<TARGET_LINKER_FILE:OpenH264::shared>"
        "-DSTATIC=$<TARGET_FILE:OpenH264::static>"
        "-DC_SHARED=$<TARGET_FILE:consumer_c_shared>"
        "-DCPP_SHARED=$<TARGET_FILE:consumer_cpp_shared>"
        "-DPC_SHARED=$<TARGET_FILE:consumer_pc_shared>"
        "-DC_STATIC=$<TARGET_FILE:consumer_c_static>"
        "-DCPP_STATIC=$<TARGET_FILE:consumer_cpp_static>"
        "-DPC_STATIC=$<TARGET_FILE:consumer_pc_static>"
        -P "${CMAKE_CURRENT_SOURCE_DIR}/mingw_artifacts.cmake"
    )
  else()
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
  endif()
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
elseif(CMAKE_SYSTEM_NAME MATCHES "^(Linux|Android)$")
  find_package(PkgConfig REQUIRED)
  pkg_check_modules(OPENH264_PC REQUIRED IMPORTED_TARGET openh264)
  add_executable(consumer_pc_shared api_smoke.c)
  target_link_libraries(consumer_pc_shared PRIVATE PkgConfig::OPENH264_PC)
  add_executable(consumer_pc_static api_smoke.c)
  set(pc_static_libraries ${OPENH264_PC_STATIC_LIBRARIES})
  list(REMOVE_ITEM pc_static_libraries openh264)
  target_include_directories(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_INCLUDE_DIRS})
  target_compile_options(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_CFLAGS_OTHER})
  target_link_directories(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_LIBRARY_DIRS})
  target_link_options(consumer_pc_static PRIVATE ${OPENH264_PC_STATIC_LDFLAGS_OTHER})
  target_link_libraries(consumer_pc_static PRIVATE
    "$<TARGET_FILE:OpenH264::static>" ${pc_static_libraries})
  foreach(kind IN ITEMS static shared)
    add_test(NAME consumer_pc_${kind} COMMAND consumer_pc_${kind})
  endforeach()
  if(ANDROID)
    get_filename_component(ndk_bin "${CMAKE_CXX_COMPILER}" DIRECTORY)
    find_program(OPENH264_READELF NAMES llvm-readelf HINTS "${ndk_bin}" NO_DEFAULT_PATH REQUIRED)
    find_program(OPENH264_NM NAMES llvm-nm HINTS "${ndk_bin}" NO_DEFAULT_PATH REQUIRED)
    if(CMAKE_ANDROID_ARCH_ABI STREQUAL "armeabi-v7a")
      set(OPENH264_EXPECTED_ARCH arm32)
    elseif(CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
      set(OPENH264_EXPECTED_ARCH arm64)
    else()
      set(OPENH264_EXPECTED_ARCH "${CMAKE_ANDROID_ARCH_ABI}")
    endif()
    set(artifact_platform android)
    set(artifact_arguments "-DSTL=${CMAKE_ANDROID_STL_TYPE}"
      "-DBUILD_DIR=${OPENH264_ANDROID_BUILD_DIR}")
  else()
    find_program(OPENH264_READELF NAMES readelf REQUIRED)
    find_program(OPENH264_NM NAMES nm REQUIRED)
    set(artifact_platform linux)
    set(artifact_arguments)
  endif()
  if(NOT OPENH264_EXPECTED_ARCH MATCHES "^(x86_64|x86|arm64|arm32)$")
    message(FATAL_ERROR "Set OPENH264_EXPECTED_ARCH to x86_64, x86, arm64, or arm32 for ELF artifact tests.")
  endif()
  if(OPENH264_EXPECTED_ARCH STREQUAL "arm32")
    add_executable(consumer_arm32_neon arm32_neon.cpp)
    target_compile_features(consumer_arm32_neon PRIVATE cxx_std_17)
    target_link_libraries(consumer_arm32_neon PRIVATE OpenH264::static)
    add_test(NAME consumer_arm32_neon COMMAND consumer_arm32_neon)
  endif()
  add_test(NAME ${artifact_platform}_library_artifacts
    COMMAND "${CMAKE_COMMAND}"
      "-DREADELF=${OPENH264_READELF}" "-DNM=${OPENH264_NM}"
      "-DARCH=${OPENH264_EXPECTED_ARCH}"
      "-DSHARED=$<TARGET_FILE:OpenH264::shared>"
      "-DSTATIC=$<TARGET_FILE:OpenH264::static>"
      "-DC_SHARED=$<TARGET_FILE:consumer_c_shared>"
      "-DCPP_SHARED=$<TARGET_FILE:consumer_cpp_shared>"
      "-DPC_SHARED=$<TARGET_FILE:consumer_pc_shared>"
      "-DC_STATIC=$<TARGET_FILE:consumer_c_static>"
      "-DCPP_STATIC=$<TARGET_FILE:consumer_cpp_static>"
      "-DPC_STATIC=$<TARGET_FILE:consumer_pc_static>"
      ${artifact_arguments}
      -P "${CMAKE_CURRENT_SOURCE_DIR}/${artifact_platform}_artifacts.cmake"
  )
endif()
