cmake_minimum_required(VERSION 3.20)

if(CMAKE_CURRENT_SOURCE_DIR STREQUAL CMAKE_CURRENT_BINARY_DIR)
  message(FATAL_ERROR "Use an out-of-source build: cmake -S . -B ../cmake-build")
endif()

project(OpenH264 VERSION 2.7.0 LANGUAGES NONE)

include(cmake/OpenH264Platform.cmake NO_POLICY_SCOPE)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(Threads REQUIRED)

set(openh264_desktop_tools_default ON)
if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
  set(openh264_desktop_tools_default OFF)
endif()
option(OPENH264_BUILD_CONSOLE "Build the upstream h264enc and h264dec tools" ${openh264_desktop_tools_default})
option(OPENH264_BUILD_UNIT_TESTS "Build the upstream GoogleTest suite" OFF)
option(BUILD_TESTING "Build the testing tree" ${openh264_desktop_tools_default})
if(CMAKE_SYSTEM_NAME STREQUAL "iOS" AND
   (OPENH264_BUILD_UNIT_TESTS OR BUILD_TESTING))
  message(FATAL_ERROR
    "Disable BUILD_TESTING and OPENH264_BUILD_UNIT_TESTS on iOS; "
    "run the console applications or installed-library consumers in an iOS simulator.")
endif()

add_library(openh264_common OBJECT
  codec/common/src/common_tables.cpp
  codec/common/src/copy_mb.cpp
  codec/common/src/cpu.cpp
  codec/common/src/deblocking_common.cpp
  codec/common/src/expand_pic.cpp
  codec/common/src/intra_pred_common.cpp
  codec/common/src/mc.cpp
  codec/common/src/memory_align.cpp
  codec/common/src/sad_common.cpp
  codec/common/src/utils.cpp
  codec/common/src/welsCodecTrace.cpp
  codec/common/src/WelsTaskThread.cpp
  codec/common/src/WelsThread.cpp
  codec/common/src/WelsThreadLib.cpp
  codec/common/src/WelsThreadPool.cpp
)
if(openh264_arch STREQUAL "arm64")
  openh264_add_assembly(openh264_common
    codec/common/arm64/copy_mb_aarch64_neon.S
    codec/common/arm64/deblocking_aarch64_neon.S
    codec/common/arm64/expand_picture_aarch64_neon.S
    codec/common/arm64/intra_pred_common_aarch64_neon.S
    codec/common/arm64/mc_aarch64_neon.S
  )
elseif(openh264_arch STREQUAL "arm32")
  openh264_add_assembly(openh264_common
    codec/common/arm/copy_mb_neon.S
    codec/common/arm/deblocking_neon.S
    codec/common/arm/expand_picture_neon.S
    codec/common/arm/intra_pred_common_neon.S
    codec/common/arm/mc_neon.S
  )
endif()

add_library(openh264_processing OBJECT
  codec/processing/src/adaptivequantization/AdaptiveQuantization.cpp
  codec/processing/src/backgrounddetection/BackgroundDetection.cpp
  codec/processing/src/common/memory.cpp
  codec/processing/src/common/WelsFrameWork.cpp
  codec/processing/src/common/WelsFrameWorkEx.cpp
  codec/processing/src/complexityanalysis/ComplexityAnalysis.cpp
  codec/processing/src/denoise/denoise.cpp
  codec/processing/src/denoise/denoise_filter.cpp
  codec/processing/src/downsample/downsample.cpp
  codec/processing/src/downsample/downsamplefuncs.cpp
  codec/processing/src/imagerotate/imagerotate.cpp
  codec/processing/src/imagerotate/imagerotatefuncs.cpp
  codec/processing/src/scenechangedetection/SceneChangeDetection.cpp
  codec/processing/src/scrolldetection/ScrollDetection.cpp
  codec/processing/src/scrolldetection/ScrollDetectionFuncs.cpp
  codec/processing/src/vaacalc/vaacalcfuncs.cpp
  codec/processing/src/vaacalc/vaacalculation.cpp
)
if(openh264_arch STREQUAL "arm64")
  openh264_add_assembly(openh264_processing
    codec/processing/src/arm64/adaptive_quantization_aarch64_neon.S
    codec/processing/src/arm64/down_sample_aarch64_neon.S
    codec/processing/src/arm64/pixel_sad_aarch64_neon.S
    codec/processing/src/arm64/vaa_calc_aarch64_neon.S
  )
elseif(openh264_arch STREQUAL "arm32")
  openh264_add_assembly(openh264_processing
    codec/processing/src/arm/adaptive_quantization.S
    codec/processing/src/arm/down_sample_neon.S
    codec/processing/src/arm/pixel_sad_neon.S
    codec/processing/src/arm/vaa_calc_neon.S
  )
endif()
target_include_directories(openh264_processing PRIVATE
  codec/processing/interface
  codec/processing/src/common
  codec/processing/src/adaptivequantization
  codec/processing/src/downsample
  codec/processing/src/scrolldetection
  codec/processing/src/vaacalc
)

add_library(openh264_encoder OBJECT
  codec/encoder/core/src/au_set.cpp
  codec/encoder/core/src/deblocking.cpp
  codec/encoder/core/src/decode_mb_aux.cpp
  codec/encoder/core/src/encode_mb_aux.cpp
  codec/encoder/core/src/encoder.cpp
  codec/encoder/core/src/encoder_data_tables.cpp
  codec/encoder/core/src/encoder_ext.cpp
  codec/encoder/core/src/get_intra_predictor.cpp
  codec/encoder/core/src/md.cpp
  codec/encoder/core/src/mv_pred.cpp
  codec/encoder/core/src/nal_encap.cpp
  codec/encoder/core/src/paraset_strategy.cpp
  codec/encoder/core/src/picture_handle.cpp
  codec/encoder/core/src/ratectl.cpp
  codec/encoder/core/src/ref_list_mgr_svc.cpp
  codec/encoder/core/src/sample.cpp
  codec/encoder/core/src/set_mb_syn_cabac.cpp
  codec/encoder/core/src/set_mb_syn_cavlc.cpp
  codec/encoder/core/src/slice_multi_threading.cpp
  codec/encoder/core/src/svc_base_layer_md.cpp
  codec/encoder/core/src/svc_enc_slice_segment.cpp
  codec/encoder/core/src/svc_encode_mb.cpp
  codec/encoder/core/src/svc_encode_slice.cpp
  codec/encoder/core/src/svc_mode_decision.cpp
  codec/encoder/core/src/svc_motion_estimate.cpp
  codec/encoder/core/src/svc_set_mb_syn_cabac.cpp
  codec/encoder/core/src/svc_set_mb_syn_cavlc.cpp
  codec/encoder/core/src/wels_preprocess.cpp
  codec/encoder/core/src/wels_task_base.cpp
  codec/encoder/core/src/wels_task_encoder.cpp
  codec/encoder/core/src/wels_task_management.cpp
  codec/encoder/plus/src/welsEncoderExt.cpp
)
if(openh264_arch STREQUAL "arm64")
  openh264_add_assembly(openh264_encoder
    codec/encoder/core/arm64/intra_pred_aarch64_neon.S
    codec/encoder/core/arm64/intra_pred_sad_3_opt_aarch64_neon.S
    codec/encoder/core/arm64/memory_aarch64_neon.S
    codec/encoder/core/arm64/pixel_aarch64_neon.S
    codec/encoder/core/arm64/reconstruct_aarch64_neon.S
    codec/encoder/core/arm64/svc_motion_estimation_aarch64_neon.S
  )
elseif(openh264_arch STREQUAL "arm32")
  openh264_add_assembly(openh264_encoder
    codec/encoder/core/arm/intra_pred_neon.S
    codec/encoder/core/arm/intra_pred_sad_3_opt_neon.S
    codec/encoder/core/arm/memory_neon.S
    codec/encoder/core/arm/pixel_neon.S
    codec/encoder/core/arm/reconstruct_neon.S
    codec/encoder/core/arm/svc_motion_estimation.S
  )
endif()
target_include_directories(openh264_encoder PRIVATE
  codec/encoder/core/inc
  codec/encoder/plus/inc
  codec/processing/interface
)

add_library(openh264_decoder OBJECT
  codec/decoder/core/src/au_parser.cpp
  codec/decoder/core/src/bit_stream.cpp
  codec/decoder/core/src/cabac_decoder.cpp
  codec/decoder/core/src/deblocking.cpp
  codec/decoder/core/src/decode_mb_aux.cpp
  codec/decoder/core/src/decode_slice.cpp
  codec/decoder/core/src/decoder.cpp
  codec/decoder/core/src/decoder_core.cpp
  codec/decoder/core/src/decoder_data_tables.cpp
  codec/decoder/core/src/error_concealment.cpp
  codec/decoder/core/src/fmo.cpp
  codec/decoder/core/src/get_intra_predictor.cpp
  codec/decoder/core/src/manage_dec_ref.cpp
  codec/decoder/core/src/memmgr_nal_unit.cpp
  codec/decoder/core/src/mv_pred.cpp
  codec/decoder/core/src/parse_mb_syn_cabac.cpp
  codec/decoder/core/src/parse_mb_syn_cavlc.cpp
  codec/decoder/core/src/pic_queue.cpp
  codec/decoder/core/src/rec_mb.cpp
  codec/decoder/core/src/wels_decoder_thread.cpp
  codec/decoder/plus/src/welsDecoderExt.cpp
)
if(openh264_arch STREQUAL "arm64")
  openh264_add_assembly(openh264_decoder
    codec/decoder/core/arm64/block_add_aarch64_neon.S
    codec/decoder/core/arm64/intra_pred_aarch64_neon.S
  )
elseif(openh264_arch STREQUAL "arm32")
  openh264_add_assembly(openh264_decoder
    codec/decoder/core/arm/block_add_neon.S
    codec/decoder/core/arm/intra_pred_neon.S
  )
endif()
target_include_directories(openh264_decoder PRIVATE
  codec/decoder/core/inc
  codec/decoder/plus/inc
)

file(CONFIGURE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/generated/version.h" CONTENT
"#ifndef VERSION_H
#define VERSION_H
#define VERSION_NUMBER \"openh264 @PROJECT_VERSION@\"
#endif
" @ONLY)

# Xcode needs a real source on each final library target to run archive/link steps.
set(openh264_library_sources codec/common/src/crt_util_safe_x.cpp)
foreach(component IN ITEMS common processing encoder decoder)
  list(APPEND openh264_library_sources "$<TARGET_OBJECTS:openh264_${component}>")
endforeach()

if(openh264_arch MATCHES "^x86")
  set(openh264_x86_sources
    codec/common/x86/cpuid.asm
    codec/common/x86/dct.asm
    codec/common/x86/deblock.asm
    codec/common/x86/expand_picture.asm
    codec/common/x86/intra_pred_com.asm
    codec/common/x86/mb_copy.asm
    codec/common/x86/mc_chroma.asm
    codec/common/x86/mc_luma.asm
    codec/common/x86/satd_sad.asm
    codec/common/x86/vaa.asm
    codec/encoder/core/x86/coeff.asm
    codec/encoder/core/x86/dct.asm
    codec/encoder/core/x86/intra_pred.asm
    codec/encoder/core/x86/matrix_transpose.asm
    codec/encoder/core/x86/memzero.asm
    codec/encoder/core/x86/quant.asm
    codec/encoder/core/x86/sample_sc.asm
    codec/encoder/core/x86/score.asm
    codec/decoder/core/x86/dct.asm
    codec/decoder/core/x86/intra_pred.asm
    codec/processing/src/x86/denoisefilter.asm
    codec/processing/src/x86/downsample_bilinear.asm
    codec/processing/src/x86/vaa.asm
  )
  openh264_add_assembly(openh264_common ${openh264_x86_sources})
endif()
if(openh264_external_objects)
  add_custom_target(${openh264_asm_target}
    DEPENDS ${openh264_external_objects}
    SOURCES ${openh264_external_sources} ${openh264_asm_dependencies}
  )
  list(APPEND openh264_library_sources ${openh264_external_objects})
endif()

add_library(openh264_static STATIC ${openh264_library_sources})
add_library(openh264_shared SHARED ${openh264_library_sources})
add_library(OpenH264::static ALIAS openh264_static)
add_library(OpenH264::shared ALIAS openh264_shared)
if(openh264_external_objects)
  add_dependencies(openh264_static ${openh264_asm_target})
  add_dependencies(openh264_shared ${openh264_asm_target})
endif()

function(openh264_configure_target target)
  target_include_directories(${target} PRIVATE
    "${CMAKE_CURRENT_BINARY_DIR}/generated"
    codec/api/wels
    codec/common/inc
    "${openh264_asm_include_dir}"
  )
  target_compile_features(${target} PRIVATE cxx_std_17)
  target_compile_definitions(${target} PRIVATE ${openh264_arch_definitions})
  if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
    target_compile_definitions(${target} PRIVATE APPLE_IOS)
    set_target_properties(${target} PROPERTIES XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED NO)
  endif()
  if(openh264_arch STREQUAL "arm32")
    target_compile_options(${target} PRIVATE -march=armv7-a -mfpu=neon)
  endif()
  if(MSVC)
    target_compile_options(${target} PRIVATE "$<$<COMPILE_LANGUAGE:CXX>:/W3;/EHsc>")
  elseif(MINGW)
    target_compile_options(${target} PRIVATE "$<$<COMPILE_LANGUAGE:CXX>:-Wall>")
  elseif(CMAKE_SYSTEM_NAME MATCHES "^(Linux|Android)$")
    target_compile_options(${target} PRIVATE
      "$<$<COMPILE_LANGUAGE:CXX>:-Wall;-fno-strict-aliasing;-fstack-protector-all>"
    )
  else()
    target_compile_options(${target} PRIVATE
      "$<$<COMPILE_LANGUAGE:CXX>:-Wall;-fstack-protector-all;-stdlib=libc++>"
    )
  endif()
  target_link_libraries(${target} PRIVATE Threads::Threads)
  set_target_properties(${target} PROPERTIES
    POSITION_INDEPENDENT_CODE ON
    CXX_EXTENSIONS OFF
    XCODE_GENERATE_SCHEME TRUE
  )
endfunction()

foreach(component IN ITEMS common processing encoder decoder static shared)
  openh264_configure_target(openh264_${component})
  if(ANDROID)
    target_compile_definitions(openh264_${component} PRIVATE ANDROID_NDK)
  endif()
endforeach()

if(ANDROID)
  target_sources(openh264_common PRIVATE "${openh264_android_cpufeatures}/cpu-features.c")
  target_include_directories(openh264_common PRIVATE "${openh264_android_cpufeatures}")
  target_compile_definitions(openh264_common PRIVATE
    android_getCpuIdArm=wels_getCpuIdArm android_setCpuArm=wels_setCpuArm
    android_getCpuCount=wels_getCpuCount android_getCpuFamily=wels_getCpuFamily
    android_getCpuFeatures=wels_getCpuFeatures android_setCpu=wels_setCpu
  )
endif()

foreach(kind IN ITEMS static shared)
  target_include_directories(openh264_${kind} PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/codec/api>"
    "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
  )
  set_target_properties(openh264_${kind} PROPERTIES
    OUTPUT_NAME openh264
    EXPORT_NAME ${kind}
    LINKER_LANGUAGE CXX
  )
endforeach()
set(openh264_public_headers
  codec/api/wels/codec_api.h
  codec/api/wels/codec_app_def.h
  codec/api/wels/codec_def.h
  codec/api/wels/codec_ver.h
)
if(WIN32)
  target_sources(openh264_shared PRIVATE openh264.def openh264.rc)
  set_target_properties(openh264_shared PROPERTIES
    ARCHIVE_OUTPUT_NAME openh264_dll
    WINDOWS_EXPORT_ALL_SYMBOLS OFF
  )
  if(MINGW)
    target_link_libraries(openh264_static INTERFACE "$<$<LINK_LANGUAGE:C>:stdc++>")
  endif()
elseif(APPLE)
  target_link_libraries(openh264_static INTERFACE "$<$<LINK_LANGUAGE:C>:c++>")
  set_target_properties(openh264_shared PROPERTIES
    VERSION "${PROJECT_VERSION}"
    SOVERSION 8
    MACHO_CURRENT_VERSION "${PROJECT_VERSION}"
    MACHO_COMPATIBILITY_VERSION "${PROJECT_VERSION}"
    MACOSX_RPATH ON
    INSTALL_NAME_DIR "@rpath"
  )
  if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
    set_target_properties(openh264_shared PROPERTIES
      FRAMEWORK TRUE
      MACOSX_FRAMEWORK_IDENTIFIER org.openh264.openh264
      MACOSX_FRAMEWORK_BUNDLE_NAME openh264
      MACOSX_FRAMEWORK_BUNDLE_VERSION "${PROJECT_VERSION}"
      MACOSX_FRAMEWORK_SHORT_VERSION_STRING "${PROJECT_VERSION}"
      PUBLIC_HEADER "${openh264_public_headers}"
    )
    target_sources(openh264_shared PRIVATE ${openh264_public_headers})
  endif()
elseif(ANDROID)
  if(CMAKE_ANDROID_STL_TYPE STREQUAL "c++_shared")
    set(openh264_android_cxx_libraries c++_shared)
    set(openh264_android_cxx_flags "-lc++_shared")
  else()
    set(openh264_android_cxx_libraries c++_static c++abi)
    set(openh264_android_cxx_flags "-lc++_static -lc++abi")
  endif()
  target_link_libraries(openh264_static INTERFACE
    "$<$<LINK_LANGUAGE:C>:${openh264_android_cxx_libraries}>")
  foreach(kind IN ITEMS static shared)
    target_link_libraries(openh264_${kind} PRIVATE m log)
  endforeach()
  target_link_options(openh264_shared PRIVATE "LINKER:-z,noexecstack" "LINKER:-z,text"
    "LINKER:-z,max-page-size=16384" "LINKER:-z,common-page-size=16384")
  target_link_options(openh264_static INTERFACE "LINKER:-z,noexecstack"
    "LINKER:-z,max-page-size=16384" "LINKER:-z,common-page-size=16384")
else()
  set_target_properties(openh264_shared PROPERTIES VERSION "${PROJECT_VERSION}" SOVERSION 8)
  target_link_libraries(openh264_static INTERFACE "$<$<LINK_LANGUAGE:C>:stdc++>")
  foreach(kind IN ITEMS static shared)
    target_link_libraries(openh264_${kind} PRIVATE m)
  endforeach()
  # The upstream ELF32 NASM objects lack a GNU-stack note but require no executable stack.
  target_link_options(openh264_static INTERFACE "LINKER:-z,noexecstack")
  target_link_options(openh264_shared PRIVATE "LINKER:-z,noexecstack" "LINKER:-z,text")
endif()

install(TARGETS openh264_static openh264_shared EXPORT OpenH264Targets
  ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
  LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
  RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
  FRAMEWORK DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)
if(MSVC)
  install(FILES "$<TARGET_PDB_FILE:openh264_shared>"
    DESTINATION "${CMAKE_INSTALL_BINDIR}" CONFIGURATIONS Debug RelWithDebInfo
  )
endif()
install(FILES ${openh264_public_headers}
  DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/wels"
)

set(openh264_cmake_dir "${CMAKE_INSTALL_LIBDIR}/cmake/OpenH264")
configure_package_config_file(cmake/OpenH264Config.cmake.in
  "${CMAKE_CURRENT_BINARY_DIR}/OpenH264Config.cmake"
  INSTALL_DESTINATION "${openh264_cmake_dir}"
)
write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/OpenH264ConfigVersion.cmake"
  VERSION "${PROJECT_VERSION}"
  COMPATIBILITY ExactVersion
)
install(EXPORT OpenH264Targets NAMESPACE OpenH264::
  DESTINATION "${openh264_cmake_dir}"
)
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/OpenH264Config.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/OpenH264ConfigVersion.cmake"
  DESTINATION "${openh264_cmake_dir}"
)

file(RELATIVE_PATH OPENH264_PC_PREFIX
  "${CMAKE_INSTALL_FULL_LIBDIR}/pkgconfig" "${CMAKE_INSTALL_PREFIX}")
foreach(dir IN ITEMS LIBDIR INCLUDEDIR)
  if(IS_ABSOLUTE "${CMAKE_INSTALL_${dir}}")
    set(OPENH264_PC_${dir} "${CMAKE_INSTALL_${dir}}")
  else()
    set(OPENH264_PC_${dir} "\${prefix}/${CMAKE_INSTALL_${dir}}")
  endif()
endforeach()
set(OPENH264_PC_LIBS "-L\"\${libdir}\" -lopenh264")
set(OPENH264_PC_LIBS_PRIVATE "-lc++ ${CMAKE_THREAD_LIBS_INIT}")
if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
  set(OPENH264_PC_LIBS_PRIVATE "-lstdc++ -lm -pthread -Wl,-z,noexecstack")
elseif(ANDROID)
  set(OPENH264_PC_LIBS_PRIVATE "${openh264_android_cxx_flags} ")
  string(APPEND OPENH264_PC_LIBS_PRIVATE
    "-lm -llog -ldl -latomic -Wl,-z,noexecstack -Wl,-z,max-page-size=16384 -Wl,-z,common-page-size=16384")
endif()
if(WIN32)
  if(MINGW)
    set(OPENH264_PC_LIBS_PRIVATE "-lstdc++ ${CMAKE_THREAD_LIBS_INIT}")
  else()
    set(OPENH264_PC_LIBS_PRIVATE "")
  endif()
  configure_file(cmake/openh264.pc.in "${CMAKE_CURRENT_BINARY_DIR}/openh264-static.pc" @ONLY)
  install(FILES "${CMAKE_CURRENT_BINARY_DIR}/openh264-static.pc"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/pkgconfig"
  )
  set(OPENH264_PC_LIBS "-L\"\${libdir}\" -lopenh264_dll")
elseif(CMAKE_SYSTEM_NAME STREQUAL "iOS")
  configure_file(cmake/openh264.pc.in "${CMAKE_CURRENT_BINARY_DIR}/openh264-static.pc" @ONLY)
  install(FILES "${CMAKE_CURRENT_BINARY_DIR}/openh264-static.pc"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/pkgconfig"
  )
  set(OPENH264_PC_LIBS "-F\"\${libdir}\" -framework openh264")
endif()
configure_file(cmake/openh264.pc.in "${CMAKE_CURRENT_BINARY_DIR}/openh264.pc" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/openh264.pc"
  DESTINATION "${CMAKE_INSTALL_LIBDIR}/pkgconfig"
)

if(OPENH264_BUILD_CONSOLE)
  add_library(openh264_console_common STATIC codec/console/common/src/read_config.cpp)
  openh264_configure_target(openh264_console_common)
  target_include_directories(openh264_console_common PUBLIC codec/console/common/inc)

  set(openh264_console_linkages static)
  if(ANDROID)
    list(APPEND openh264_console_linkages shared)
  endif()
  set(openh264_console_targets)
  foreach(kind IN LISTS openh264_console_linkages)
    if(kind STREQUAL "shared")
      set(suffix _shared)
    else()
      set(suffix "")
    endif()
    add_executable(h264enc${suffix} codec/console/enc/src/welsenc.cpp)
    target_include_directories(h264enc${suffix} PRIVATE
      codec/encoder/core/inc
      codec/encoder/plus/inc
      codec/processing/interface
    )
    add_executable(h264dec${suffix}
      codec/console/dec/src/h264dec.cpp
      codec/console/dec/src/d3d9_utils.cpp
    )
    target_include_directories(h264dec${suffix} PRIVATE codec/console/dec/inc)
    if(WIN32)
      target_link_libraries(h264dec${suffix} PRIVATE user32 gdi32)
    endif()
    foreach(target IN ITEMS h264enc${suffix} h264dec${suffix})
      openh264_configure_target(${target})
      target_link_libraries(${target} PRIVATE OpenH264::${kind} openh264_console_common)
      if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
        target_sources(${target} PRIVATE "cmake/ios/${target}_main.cpp")
        set_target_properties(${target} PROPERTIES
          MACOSX_BUNDLE TRUE
          MACOSX_BUNDLE_GUI_IDENTIFIER "org.openh264.${target}"
          MACOSX_BUNDLE_BUNDLE_NAME "${target}"
          MACOSX_BUNDLE_BUNDLE_VERSION "${PROJECT_VERSION}"
          MACOSX_BUNDLE_SHORT_VERSION_STRING "${PROJECT_VERSION}"
        )
      else()
        set_target_properties(${target} PROPERTIES
          XCODE_SCHEME_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
          VS_DEBUGGER_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        )
      endif()
      list(APPEND openh264_console_targets ${target})
    endforeach()
  endforeach()
  set_property(DIRECTORY PROPERTY VS_STARTUP_PROJECT h264enc)
  install(TARGETS ${openh264_console_targets}
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
    BUNDLE DESTINATION "${CMAKE_INSTALL_BINDIR}"
  )
endif()

include(CTest)
if(OPENH264_BUILD_UNIT_TESTS AND NOT BUILD_TESTING)
  message(FATAL_ERROR "OPENH264_BUILD_UNIT_TESTS requires BUILD_TESTING=ON.")
endif()
if(BUILD_TESTING)
  foreach(kind IN ITEMS static shared)
    add_executable(openh264_${kind}_smoke test/cmake/codec_smoke.cpp)
    target_compile_features(openh264_${kind}_smoke PRIVATE cxx_std_17)
    target_link_libraries(openh264_${kind}_smoke PRIVATE OpenH264::${kind})
    set_target_properties(openh264_${kind}_smoke PROPERTIES XCODE_GENERATE_SCHEME TRUE)
    add_test(NAME openh264_${kind}_roundtrip COMMAND openh264_${kind}_smoke)
  endforeach()
  if(OPENH264_BUILD_CONSOLE)
    foreach(kind IN LISTS openh264_console_linkages)
      if(kind STREQUAL "shared")
        set(suffix _shared)
      else()
        set(suffix "")
      endif()
      add_test(NAME openh264_console${suffix}_roundtrip
        COMMAND "${CMAKE_COMMAND}"
          "-DENCODER=$<TARGET_FILE:h264enc${suffix}>"
          "-DDECODER=$<TARGET_FILE:h264dec${suffix}>"
          "-DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/res/CiscoVT2people_160x96_6fps.yuv"
          "-DOUTPUT_DIR=${CMAKE_CURRENT_BINARY_DIR}/console-roundtrip${suffix}/$<CONFIG>"
          "-DEMULATOR=${CMAKE_CROSSCOMPILING_EMULATOR}"
          -P "${CMAKE_CURRENT_SOURCE_DIR}/test/cmake/console_roundtrip.cmake"
      )
    endforeach()
  endif()
  if(OPENH264_BUILD_UNIT_TESTS)
    include(cmake/OpenH264Tests.cmake)
  endif()
  if(ANDROID AND OPENH264_BUILD_CONSOLE AND OPENH264_BUILD_UNIT_TESTS)
    include(cmake/OpenH264AndroidTests.cmake)
  endif()
endif()
