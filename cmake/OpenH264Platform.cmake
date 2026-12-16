if(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
  if(NOT CMAKE_OSX_ARCHITECTURES)
    set(CMAKE_OSX_ARCHITECTURES "${CMAKE_HOST_SYSTEM_PROCESSOR}" CACHE STRING
      "Target macOS architecture (arm64 or x86_64)" FORCE)
  endif()
  set_property(CACHE CMAKE_OSX_ARCHITECTURES PROPERTY STRINGS arm64 x86_64)
  if(NOT CMAKE_OSX_ARCHITECTURES MATCHES "^(arm64|x86_64)$")
    message(FATAL_ERROR "Use macOS arm64 or x86_64, one architecture per build directory.")
  endif()
  enable_language(C CXX)
  if(NOT CMAKE_CXX_COMPILER_ID MATCHES "^(AppleClang|Clang)$")
    message(FATAL_ERROR "macOS builds require Clang and the macOS SDK.")
  endif()
  set(openh264_arch "${CMAKE_OSX_ARCHITECTURES}")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Windows")
  if(CMAKE_VERSION VERSION_LESS 3.25)
    message(FATAL_ERROR "Windows builds require CMake 3.25 or newer.")
  endif()
  cmake_policy(SET CMP0141 NEW)
  if(NOT DEFINED CMAKE_MSVC_DEBUG_INFORMATION_FORMAT)
    # Embed compiler debug information so installed static libraries need no compiler PDBs.
    set(CMAKE_MSVC_DEBUG_INFORMATION_FORMAT "$<$<CONFIG:Debug,RelWithDebInfo>:Embedded>")
  endif()
  enable_language(C CXX RC)
  if(MINGW)
    if(NOT CMAKE_C_COMPILER_ID STREQUAL "GNU" OR NOT CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
      message(FATAL_ERROR "MinGW builds currently support GCC x64/x86; LLVM-MinGW is not yet supported.")
    endif()
    include(CheckCXXSourceCompiles)
    check_cxx_source_compiles("
#if !defined(__x86_64__)
#error Not an x86_64 target
#endif
int main() { return 0; }
" OPENH264_MINGW_X86_64)
    check_cxx_source_compiles("
#if !defined(__i386__)
#error Not an x86 target
#endif
int main() { return 0; }
" OPENH264_MINGW_X86)
    if(OPENH264_MINGW_X86_64)
      set(openh264_processor x64)
    elseif(OPENH264_MINGW_X86)
      set(openh264_processor x86)
    else()
      message(FATAL_ERROR "MinGW builds require a GCC compiler targeting Windows x64 or x86.")
    endif()
    message(STATUS "OpenH264 MinGW-w64 GCC target: ${openh264_processor}")
  elseif(MSVC)
    if(CMAKE_VS_PLATFORM_NAME)
      set(openh264_processor "${CMAKE_VS_PLATFORM_NAME}")
    else()
      set(openh264_processor "${MSVC_CXX_ARCHITECTURE_ID}")
    endif()
  else()
    message(FATAL_ERROR "Windows builds require MSVC, clang-cl, or MinGW-w64 GCC.")
  endif()
  string(TOLOWER "${openh264_processor}" openh264_processor)
  if(openh264_processor MATCHES "^(x64|amd64|x86_64)$")
    set(openh264_arch x86_64)
  elseif(openh264_processor MATCHES "^(win32|x86)$")
    set(openh264_arch x86)
  elseif(openh264_processor STREQUAL "arm64")
    set(openh264_arch arm64)
  else()
    message(FATAL_ERROR "Unsupported Windows target '${openh264_processor}'; use x64, Win32, or ARM64.")
  endif()
else()
  message(FATAL_ERROR "This CMake build currently supports macOS and Windows only.")
endif()

if(WIN32)
  set(openh264_asm_extension obj)
else()
  set(openh264_asm_extension o)
endif()

if(openh264_arch STREQUAL "arm64")
  set(openh264_arch_definitions HAVE_NEON_AARCH64)
  set(openh264_asm_include_dir codec/common/arm64)
  if(WIN32)
    get_filename_component(openh264_compiler_dir "${CMAKE_CXX_COMPILER}" DIRECTORY)
    set(openh264_clang_hints "$ENV{ProgramFiles}/LLVM/bin" "${openh264_compiler_dir}")
    string(REGEX REPLACE ",.*$" "" openh264_vs_root "${CMAKE_GENERATOR_INSTANCE}")
    foreach(root IN ITEMS "${openh264_vs_root}" "$ENV{VSINSTALLDIR}")
      if(IS_ABSOLUTE "${root}")
        list(APPEND openh264_clang_hints
          "${root}/VC/Tools/Llvm/ARM64/bin"
          "${root}/VC/Tools/Llvm/x64/bin"
          "${root}/VC/Tools/Llvm/bin"
        )
      endif()
    endforeach()
    find_program(OPENH264_CLANG_EXECUTABLE NAMES clang
      HINTS ${openh264_clang_hints}
      DOC "Clang assembler driver for Windows ARM64" REQUIRED
    )
    set(openh264_assembler "${OPENH264_CLANG_EXECUTABLE}")
    set(openh264_asm_flags --target=aarch64-pc-windows-msvc -x assembler-with-cpp
      -DHAVE_NEON_AARCH64 -c)
    set(openh264_asm_dependencies
      codec/common/arm64/arm_arch64_common_macro.S
      codec/common/arm64/arm_aarch64_common.h
    )
    set(openh264_asm_directory arm64-asm)
    set(openh264_asm_target openh264_arm64_asm)
  else()
    enable_language(ASM)
  endif()
else()
  find_program(OPENH264_NASM_EXECUTABLE NAMES nasm
    DOC "NASM assembler for x86/x86_64" REQUIRED)
  set(openh264_assembler "${OPENH264_NASM_EXECUTABLE}")
  set(openh264_arch_definitions X86_ASM HAVE_AVX2)
  set(openh264_asm_include_dir codec/common/x86)
  set(openh264_asm_dependencies codec/common/x86/asm_inc.asm)
  set(openh264_asm_directory nasm)
  set(openh264_asm_target openh264_x86_asm)
  if(NOT WIN32)
    set(openh264_asm_flags -f macho64 -DPREFIX -DUNIX64 -DHAVE_AVX2)
  elseif(openh264_arch STREQUAL "x86_64")
    set(openh264_asm_flags -f win64 -DWIN64 -DHAVE_AVX2)
  else()
    set(openh264_asm_flags -f win32 -DPREFIX -DX86_32 -DHAVE_AVX2)
    list(APPEND openh264_arch_definitions X86_32_ASM)
  endif()
endif()

set(openh264_external_objects)
set(openh264_external_sources)
function(openh264_add_assembly target)
  if(APPLE AND openh264_arch STREQUAL "arm64")
    target_sources(${target} PRIVATE ${ARGN})
    return()
  endif()
  # External objects let both Xcode and Visual Studio use the upstream assemblers.
  # Assembly flags do not depend on Debug/Release, so configurations share these objects.
  foreach(source IN LISTS ARGN)
    set(object "${CMAKE_CURRENT_BINARY_DIR}/${openh264_asm_directory}/${source}.${openh264_asm_extension}")
    get_filename_component(object_dir "${object}" DIRECTORY)
    add_custom_command(OUTPUT "${object}"
      COMMAND "${CMAKE_COMMAND}" -E make_directory "${object_dir}"
      COMMAND "${openh264_assembler}" ${openh264_asm_flags}
        "-I${CMAKE_CURRENT_SOURCE_DIR}/${openh264_asm_include_dir}/"
        "${CMAKE_CURRENT_SOURCE_DIR}/${source}" -o "${object}"
      DEPENDS "${source}" ${openh264_asm_dependencies} "${openh264_assembler}"
      COMMENT "Assembling ${source} for ${CMAKE_SYSTEM_NAME} ${openh264_arch}"
      VERBATIM
    )
    set_source_files_properties("${object}" PROPERTIES GENERATED TRUE EXTERNAL_OBJECT TRUE)
    list(APPEND openh264_external_objects "${object}")
    list(APPEND openh264_external_sources "${source}")
  endforeach()
  set(openh264_external_objects "${openh264_external_objects}" PARENT_SCOPE)
  set(openh264_external_sources "${openh264_external_sources}" PARENT_SCOPE)
endfunction()
