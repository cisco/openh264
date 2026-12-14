cmake_minimum_required(VERSION 3.20)

if(CMAKE_CURRENT_SOURCE_DIR STREQUAL CMAKE_CURRENT_BINARY_DIR)
  message(FATAL_ERROR "Use an out-of-source build: cmake -S . -B ../cmake-build")
endif()

project(OpenH264 VERSION 2.7.0 LANGUAGES NONE)

if(NOT CMAKE_OSX_ARCHITECTURES)
  set(CMAKE_OSX_ARCHITECTURES "${CMAKE_HOST_SYSTEM_PROCESSOR}" CACHE STRING
    "Target macOS architecture (arm64 or x86_64)" FORCE)
endif()
set_property(CACHE CMAKE_OSX_ARCHITECTURES PROPERTY STRINGS arm64 x86_64)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "Darwin" OR
   NOT CMAKE_OSX_ARCHITECTURES MATCHES "^(arm64|x86_64)$")
  message(FATAL_ERROR
    "This CMake build supports macOS arm64 or x86_64, one architecture per build directory.")
endif()
enable_language(C CXX)
if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(AppleClang|Clang)$")
  message(FATAL_ERROR "This CMake build requires Clang and the macOS SDK.")
endif()

if(CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
  enable_language(ASM)
  set(openh264_arch_definitions HAVE_NEON_AARCH64)
  set(openh264_asm_include_dir codec/common/arm64)
else()
  find_program(OPENH264_NASM_EXECUTABLE NAMES nasm
    DOC "NASM assembler for macOS x86_64" REQUIRED)
  set(openh264_arch_definitions X86_ASM HAVE_AVX2)
  set(openh264_asm_include_dir codec/common/x86)
endif()

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(Threads REQUIRED)

option(OPENH264_BUILD_CONSOLE "Build the upstream h264enc and h264dec tools" ON)
option(OPENH264_BUILD_UNIT_TESTS "Build the upstream GoogleTest suite" OFF)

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
if(CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
  target_sources(openh264_common PRIVATE
    codec/common/arm64/copy_mb_aarch64_neon.S
    codec/common/arm64/deblocking_aarch64_neon.S
    codec/common/arm64/expand_picture_aarch64_neon.S
    codec/common/arm64/intra_pred_common_aarch64_neon.S
    codec/common/arm64/mc_aarch64_neon.S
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
if(CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
  target_sources(openh264_processing PRIVATE
    codec/processing/src/arm64/adaptive_quantization_aarch64_neon.S
    codec/processing/src/arm64/down_sample_aarch64_neon.S
    codec/processing/src/arm64/pixel_sad_aarch64_neon.S
    codec/processing/src/arm64/vaa_calc_aarch64_neon.S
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
if(CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
  target_sources(openh264_encoder PRIVATE
    codec/encoder/core/arm64/intra_pred_aarch64_neon.S
    codec/encoder/core/arm64/intra_pred_sad_3_opt_aarch64_neon.S
    codec/encoder/core/arm64/memory_aarch64_neon.S
    codec/encoder/core/arm64/pixel_aarch64_neon.S
    codec/encoder/core/arm64/reconstruct_aarch64_neon.S
    codec/encoder/core/arm64/svc_motion_estimation_aarch64_neon.S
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
if(CMAKE_OSX_ARCHITECTURES STREQUAL "arm64")
  target_sources(openh264_decoder PRIVATE
    codec/decoder/core/arm64/block_add_aarch64_neon.S
    codec/decoder/core/arm64/intra_pred_aarch64_neon.S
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

if(CMAKE_OSX_ARCHITECTURES STREQUAL "x86_64")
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
  # Custom NASM rules also work with Xcode, which cannot compile ASM_NASM sources.
  # The assembler inputs and flags are identical for all build configurations.
  set(openh264_x86_objects)
  foreach(source IN LISTS openh264_x86_sources)
    set(object "${CMAKE_CURRENT_BINARY_DIR}/nasm/${source}.o")
    get_filename_component(object_dir "${object}" DIRECTORY)
    add_custom_command(OUTPUT "${object}"
      COMMAND "${CMAKE_COMMAND}" -E make_directory "${object_dir}"
      COMMAND "${OPENH264_NASM_EXECUTABLE}" -f macho64 -DPREFIX -DUNIX64 -DHAVE_AVX2
        "-I${CMAKE_CURRENT_SOURCE_DIR}/codec/common/x86/"
        "${CMAKE_CURRENT_SOURCE_DIR}/${source}" -o "${object}"
      DEPENDS "${source}" codec/common/x86/asm_inc.asm "${OPENH264_NASM_EXECUTABLE}"
      COMMENT "Assembling ${source} for macOS x86_64"
      VERBATIM
    )
    set_source_files_properties("${object}" PROPERTIES GENERATED TRUE EXTERNAL_OBJECT TRUE)
    list(APPEND openh264_x86_objects "${object}")
  endforeach()
  add_custom_target(openh264_x86_asm
    DEPENDS ${openh264_x86_objects}
    SOURCES ${openh264_x86_sources} codec/common/x86/asm_inc.asm
  )
  list(APPEND openh264_library_sources ${openh264_x86_objects})
endif()

add_library(openh264_static STATIC ${openh264_library_sources})
add_library(openh264_shared SHARED ${openh264_library_sources})
add_library(OpenH264::static ALIAS openh264_static)
add_library(OpenH264::shared ALIAS openh264_shared)
if(CMAKE_OSX_ARCHITECTURES STREQUAL "x86_64")
  add_dependencies(openh264_static openh264_x86_asm)
  add_dependencies(openh264_shared openh264_x86_asm)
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
  target_compile_options(${target} PRIVATE
    "$<$<COMPILE_LANGUAGE:CXX>:-Wall;-fstack-protector-all;-stdlib=libc++>"
  )
  target_link_libraries(${target} PRIVATE Threads::Threads)
  set_target_properties(${target} PROPERTIES
    POSITION_INDEPENDENT_CODE ON
    CXX_EXTENSIONS OFF
    XCODE_GENERATE_SCHEME TRUE
  )
endfunction()

foreach(component IN ITEMS common processing encoder decoder static shared)
  openh264_configure_target(openh264_${component})
endforeach()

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
target_link_libraries(openh264_static INTERFACE "$<$<LINK_LANGUAGE:C>:c++>")
set_target_properties(openh264_shared PROPERTIES
  VERSION "${PROJECT_VERSION}"
  SOVERSION 8
  MACHO_CURRENT_VERSION "${PROJECT_VERSION}"
  MACHO_COMPATIBILITY_VERSION "${PROJECT_VERSION}"
  MACOSX_RPATH ON
  INSTALL_NAME_DIR "@rpath"
)

install(TARGETS openh264_static openh264_shared EXPORT OpenH264Targets
  ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
  LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
)
install(FILES
  codec/api/wels/codec_api.h
  codec/api/wels/codec_app_def.h
  codec/api/wels/codec_def.h
  codec/api/wels/codec_ver.h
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
configure_file(cmake/openh264.pc.in "${CMAKE_CURRENT_BINARY_DIR}/openh264.pc" @ONLY)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/openh264.pc"
  DESTINATION "${CMAKE_INSTALL_LIBDIR}/pkgconfig"
)

if(OPENH264_BUILD_CONSOLE)
  add_library(openh264_console_common STATIC codec/console/common/src/read_config.cpp)
  openh264_configure_target(openh264_console_common)
  target_include_directories(openh264_console_common PUBLIC codec/console/common/inc)

  add_executable(h264enc codec/console/enc/src/welsenc.cpp)
  target_include_directories(h264enc PRIVATE
    codec/encoder/core/inc
    codec/encoder/plus/inc
    codec/processing/interface
  )
  add_executable(h264dec
    codec/console/dec/src/h264dec.cpp
    codec/console/dec/src/d3d9_utils.cpp
  )
  target_include_directories(h264dec PRIVATE codec/console/dec/inc)
  foreach(target IN ITEMS h264enc h264dec)
    openh264_configure_target(${target})
    target_link_libraries(${target} PRIVATE OpenH264::static openh264_console_common)
    set_target_properties(${target} PROPERTIES
      XCODE_GENERATE_SCHEME TRUE
      XCODE_SCHEME_WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
    )
  endforeach()
  install(TARGETS h264enc h264dec RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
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
    add_test(NAME openh264_console_roundtrip
      COMMAND "${CMAKE_COMMAND}"
        "-DENCODER=$<TARGET_FILE:h264enc>"
        "-DDECODER=$<TARGET_FILE:h264dec>"
        "-DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/res/CiscoVT2people_160x96_6fps.yuv"
        "-DOUTPUT_DIR=${CMAKE_CURRENT_BINARY_DIR}/console-roundtrip/$<CONFIG>"
        -P "${CMAKE_CURRENT_SOURCE_DIR}/test/cmake/console_roundtrip.cmake"
    )
  endif()
  if(OPENH264_BUILD_UNIT_TESTS)
    include(cmake/OpenH264Tests.cmake)
  endif()
endif()
