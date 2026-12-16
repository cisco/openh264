OpenH264
========
OpenH264 is a codec library which supports H.264 encoding and decoding. It is suitable for use in real time applications such as WebRTC. See http://www.openh264.org/ for more details.

Encoder Features
----------------
- Constrained Baseline Profile up to Level 5.2 (Max frame size is 36864 macro-blocks)
- Arbitrary resolution, not constrained to multiples of 16x16
- Rate control with adaptive quantization, or constant quantization
- Slice options: 1 slice per frame, N slices per frame, N macroblocks per slice, or N bytes per slice
- Multiple threads automatically used for multiple slices
- Temporal scalability up to 4 layers in a dyadic hierarchy
- Simulcast AVC up to 4 resolutions from a single input
- Spatial simulcast up to 4 resolutions from a single input
- Long Term Reference (LTR) frames
- Memory Management Control Operation (MMCO)
- Reference picture list modification
- Single reference frame for inter prediction
- Multiple reference frames when using LTR and/or 3-4 temporal layers
- Periodic and on-demand Instantaneous Decoder Refresh (IDR) frame insertion
- Dynamic changes to bit rate, frame rate, and resolution
- Annex B byte stream output
- YUV 4:2:0 planar input

Decoder Features
----------------
- Constrained Baseline Profile up to Level 5.2 (Max frame size is 36864 macro-blocks)
- Arbitrary resolution, not constrained to multiples of 16x16
- Single thread for all slices
- Long Term Reference (LTR) frames
- Memory Management Control Operation (MMCO)
- Reference picture list modification
- Multiple reference frames when specified in Sequence Parameter Set (SPS)
- Annex B byte stream input
- YUV 4:2:0 planar output

OS Support
----------
- Windows 64-bit and 32-bit
- Mac OS X 64-bit and 32-bit
- Mac OS X ARM64
- Linux 64-bit and 32-bit
- Android 64-bit and 32-bit
- iOS 64-bit and 32-bit
- Windows Phone 32-bit

Architectures verified to be working
----------
- ppc64el

Processor Support
-----------------
- Intel x86 optionally with MMX/SSE (no AVX yet, help is welcome)
- ARMv7 optionally with NEON, AArch64 optionally with NEON
- Any architecture using C/C++ fallback functions

Building the Library
--------------------
NASM needed to be installed for assembly code: workable version 2.10.06 or above, NASM can be downloaded from http://www.nasm.us/.
For Mac OSX 64-bit NASM needed to be below version 2.11.08 as NASM 2.11.08 will introduce error when using RIP-relative addresses in Mac OSX 64-bit

To build the arm assembly for Windows Phone, gas-preprocessor is required. It can be downloaded from git://git.libav.org/gas-preprocessor.git

For Android Builds
------------------
To build for android platform, You need to install android sdk and ndk. You also need to export `**ANDROID_SDK**/tools` to PATH. On Linux, this can be done by

    export PATH=**ANDROID_SDK**/tools:$PATH

The codec and demo can be built by

    make OS=android NDKROOT=**ANDROID_NDK** TARGET=**ANDROID_TARGET**

Valid `**ANDROID_TARGET**` can be found in `**ANDROID_SDK**/platforms`, such as `android-12`.
You can also set `ARCH`, `NDKLEVEL` according to your device and NDK version.
`ARCH` specifies the architecture of android device. Currently `arm`, `arm64`, `x86` and `x86_64` are supported, the default is `arm`. (`mips` and `mips64` can also be used, but there's no specific optimization for those architectures.)
`NDKLEVEL` specifies android api level, the default is 12. Available possibilities can be found in `**ANDROID_NDK**/platforms`, such as `android-21` (strip away the `android-` prefix).

By default these commands build for the `armeabi-v7a` ABI. To build for the other android
ABIs, add `ARCH=arm64`, `ARCH=x86`, `ARCH=x86_64`, `ARCH=mips` or `ARCH=mips64`.
To build for the older `armeabi` ABI (which has armv5te as baseline), add `APP_ABI=armeabi` (`ARCH=arm` is implicit).
To build for 64-bit ABI, such as `arm64`, explicitly set `NDKLEVEL` to 21 or higher.

For iOS Builds
--------------
You can build the libraries and demo applications using xcode project files
located in `codec/build/iOS/dec` and `codec/build/iOS/enc`.

You can also build the libraries (but not the demo applications) using the
make based build system from the command line. Build with

    make OS=ios ARCH=**ARCH**

Valid values for `**ARCH**` are the normal iOS architecture names such as
`armv7`, `armv7s`, `arm64`, and `i386` and `x86_64` for the simulator.
Another settable iOS specific parameter
is `SDK_MIN`, specifying the minimum deployment target for the built library.
For other details on building using make on the command line, see
'For All Platforms' below.

For Linux Builds
--------------

You can build the libraries (but not the demo applications) using the
make based build system from the command line. Build with

    make OS=linux ARCH=**ARCH**

 You can set `ARCH` according to your linux device .
`ARCH` specifies the architecture of the device. Currently `arm`, `arm64`, `x86` and `x86_64` are supported   

 NOTICE:
 	If your computer is x86 architecture, for build the libnary which be used on arm/aarch64 machine, you may need to use cross-compiler, for example:
 		make OS=linux CC=aarch64-linux-gnu-gcc CXX=aarch64-linux-gnu-g++ ARCH=arm64
   		 or
    	make OS=linux CC=arm-linux-gnueabi-gcc CXX=arm-linux-gnueabi-g++ ARCH=arm


For Windows Builds
------------------

"make" must be installed. It is recommended to install the Cygwin and "make" must be selected to be included in the installation. After the installation, please add the Cygwin bin path to your PATH.

openh264/build/AutoBuildForWindows.bat is provided to help compile the libraries on Windows platform.  
Usage of the .bat script:  

    `AutoBuildForWindows.bat Win32-Release-ASM` for x86 Release build  
    `AutoBuildForWindows.bat Win64-Release-ASM` for x86_64 Release build  
    `AutoBuildForWindows.bat ARM64-Release-ASM` for arm64 release build  
for more usage, please refer to the .bat script help.  

For All Platforms
-------------------

Using make
----------

From the main project directory:
- `make` for automatically detecting architecture and building accordingly
- `make ARCH=i386` for x86 32-bit builds
- `make ARCH=x86_64` for x86 64-bit builds
- `make ARCH=arm64` for arm64 Mac 64-bit builds
- `make V=No` for a silent build (not showing the actual compiler commands)
- `make DEBUGSYMBOLS=True` for two libraries, one is normal libraries, another one is removed the debugging symbol table entries (those created by the -g option)

The command line programs `h264enc` and `h264dec` will appear in the main project directory.

A shell script to run the command-line apps is in `testbin/CmdLineExample.sh`

Usage information can be found in `testbin/CmdLineReadMe`

Using meson
-----------

Meson build definitions have been added, and are known to work on Linux
and Windows, for x86 and x86 64-bit.

See <http://mesonbuild.com/Installing.html> for instructions on how to
install meson, then:

``` shell
meson setup builddir
ninja -C builddir
```

Run the tests with:

``` shell
meson test -C builddir -v
```

Install with:

``` shell
ninja -C builddir install
```

Using CMake on macOS
-------------------

The native CMake build supports macOS arm64 and x86_64. It requires CMake
3.20 or newer and Clang with a macOS SDK from Xcode or Command Line Tools.
It builds both static and shared libraries directly from the sources, with
architecture-specific assembly enabled in both Release and Debug builds:

- arm64 uses NEON assembly and does not require NASM.
- x86_64 requires NASM on `PATH` (or `-DOPENH264_NASM_EXECUTABLE=/path/to/nasm`).
  It builds the upstream x86 assembly, including SSE/AVX2 implementations, with
  runtime CPU feature detection; C/C++ code is not globally compiled for AVX2.

Set `CMAKE_OSX_ARCHITECTURES` to exactly `arm64` or `x86_64`; when omitted it
defaults to CMake's host architecture. Use separate build and install directories
for each architecture. Multi-architecture/universal builds are not supported.
The original `h264enc` and `h264dec` console tools are built by default and
installed into `bin/`; disable them with `-DOPENH264_BUILD_CONSOLE=OFF`.
The existing Make and Meson builds are unchanged.

From the source directory, use a separate build directory:

``` shell
cmake -S . -B ../cmake-arm64 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../cmake-arm64/install"
cmake --build ../cmake-arm64 --parallel 4
ctest --test-dir ../cmake-arm64 --output-on-failure
cmake --install ../cmake-arm64
```

For Intel/x64 libraries, use the same targets with `x86_64`:

``` shell
cmake -S . -B ../cmake-x86_64 -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES=x86_64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../cmake-x86_64/install"
cmake --build ../cmake-x86_64 --parallel 4
ctest --test-dir ../cmake-x86_64 --output-on-failure
cmake --install ../cmake-x86_64
```

Apple Silicon can build x86_64 libraries with the macOS SDK, but running the
x86_64 console tools and tests requires Rosetta. Building does not install Rosetta.
The x86_64 examples target macOS 12.0 or newer; adjust
`CMAKE_OSX_DEPLOYMENT_TARGET` to a minimum version supported by your Xcode/SDK.

Installation includes `libopenh264.a`, `libopenh264.2.7.0.dylib` with ABI-8 and
unversioned symlinks, public headers, CMake package exports, and pkg-config
metadata. The shared library uses an `@rpath` install name. No installed
libraries outside the chosen prefix are modified.

To generate an Xcode project instead, use a different build directory. This
requires a working full Xcode installation, not just Command Line Tools:

``` shell
cmake -S . -B ../cmake-arm64-xcode -G Xcode \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../cmake-arm64-xcode/install"
cmake --build ../cmake-arm64-xcode --config Debug --parallel 4
ctest --test-dir ../cmake-arm64-xcode -C Debug --output-on-failure
cmake --install ../cmake-arm64-xcode --config Debug
```

The generated project is `../cmake-arm64-xcode/OpenH264.xcodeproj`. Xcode build
outputs are in the build directory's `Debug/` or `Release/` subdirectory;
installed libraries are in the chosen prefix's `lib/` directory. For Release,
use `--config Release` for building/installing and `-C Release` for testing.
Install Debug and Release into separate prefixes if both must be retained,
because their installed library names are identical.

For an x86_64 Xcode project:

``` shell
cmake -S . -B ../cmake-x86_64-xcode -G Xcode \
  -DCMAKE_OSX_ARCHITECTURES=x86_64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../cmake-x86_64-xcode/install"
cmake --build ../cmake-x86_64-xcode --config Debug --parallel 4
ctest --test-dir ../cmake-x86_64-xcode -C Debug --output-on-failure
cmake --install ../cmake-x86_64-xcode --config Debug
```

Open `../cmake-x86_64-xcode/OpenH264.xcodeproj` and select the console or test
scheme to debug it. NASM objects are generated by CMake and shared between
configurations because their assembler flags are identical; the original
Makefile is not invoked. On Apple Silicon, use an x86_64/Rosetta run destination
for this project.

### macOS CI validation

[macOS CMake CI](.github/workflows/cmake-macos.yml) runs ARM64 on `macos-15`
and x86_64 on `macos-15-intel`, checking that the runner architecture matches
the target. Its eight jobs cover both Xcode and Unix Makefiles in Debug and
Release. Xcode jobs build the generated project directly with `xcodebuild`;
Makefiles jobs invoke `make`. Both run the original UTs and codec/console tests.

Each job installs and relocates the package, then builds and runs independent
C/C++ static and shared consumers. Checks validate Mach-O architecture, ABI-8
install names and symlinks, public exports, and actual dylib dependencies.
The installed console tools also perform a file round-trip. Packages are
archived before uploading to preserve library symlinks. This workflow runs on
the dedicated `ci/native-cmake-windows` branch and relevant pull requests;
adding these CI cases does not require changing the feature branch.

The two CTest smoke tests exercise encoding and decoding through the static and
shared libraries without downloading test dependencies. A console round-trip
test also checks the original tools against a sample YUV file. For a library-only
build, set `-DBUILD_TESTING=OFF`, `-DOPENH264_BUILD_CONSOLE=OFF`, and
`-DOPENH264_BUILD_UNIT_TESTS=OFF`. The GMP plugin and single-build universal binaries
are not part of this CMake build.

### Original console tools and GoogleTest unit tests

The original console entry points are used without modification. For example,
from the source directory after an Xcode Debug build:

``` shell
../cmake-arm64-xcode/Debug/h264enc \
  -org res/CiscoVT2people_160x96_6fps.yuv \
  -bf ../cmake-arm64-xcode/sample.264 \
  -sw 160 -sh 96 -numl 1 -dw 0 160 -dh 0 96 \
  -frin 6 -frout 0 6 -numtl 1 -frms 4 -rc -1 -threadIdc 1
../cmake-arm64-xcode/Debug/h264dec \
  ../cmake-arm64-xcode/sample.264 ../cmake-arm64-xcode/sample.yuv
```

`OPENH264_BUILD_UNIT_TESTS` is an explicit opt-in (default `OFF`), so ordinary
library/console builds do not need GoogleTest. Enabling it requires
`BUILD_TESTING=ON` and adds `codec_unittest`, containing the upstream API, common,
decoder, encoder, and processing tests. Its source lists follow the repository's
`test/*/targets.mk` files and use the original entry point; the smoke tests are
not a replacement for this suite. The same option works for both architectures;
use `-DCMAKE_OSX_ARCHITECTURES=x86_64` and the x86_64 build directory for Intel UTs.

Use the upstream bootstrap target to obtain its pinned GoogleTest v1.15.2:

``` shell
make gtest-bootstrap
cmake -S . -B ../cmake-arm64-xcode -G Xcode \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../cmake-arm64-xcode/install" \
  -DBUILD_TESTING=ON -DOPENH264_BUILD_UNIT_TESTS=ON
cmake --build ../cmake-arm64-xcode --config Debug --parallel 4
../cmake-arm64-xcode/Debug/codec_unittest --gtest_list_tests
../cmake-arm64-xcode/Debug/codec_unittest --gtest_filter=EncoderInitTest.JustInit --seed=1
ctest --test-dir ../cmake-arm64-xcode -C Debug -L unit --output-on-failure
```

CMake uses the local `gtest` checkout when present, otherwise an
installed GoogleTest package (1.15.2 or newer, selectable with `GTest_DIR`).
Configuration never downloads dependencies implicitly; missing GoogleTest is
reported as an error when unit tests are enabled. GoogleTest itself and
`codec_unittest` are not installed with the library.

Select the `h264enc`, `h264dec`, or `codec_unittest` scheme in Xcode and use
Run/Debug. Their generated schemes use the source directory as the working
directory, so relative `res/` and `testbin/` paths resolve correctly. Set console
arguments in **Edit Scheme > Run > Arguments**. For a single unit test, use
`--gtest_filter=SuiteName.TestName`; `--seed=1` fixes the upstream test RNG seed.
These are GoogleTest console tests, not XCTest bundles. CTest discovers the
individual cases with the `openh264.` prefix and the `unit` label, retaining
parameter indices for stable names. Cases marked `DISABLED_` in the original
tests remain disabled.

Downstream CMake projects can set `CMAKE_PREFIX_PATH` to the installation prefix
and use either exported target:

``` cmake
find_package(OpenH264 CONFIG REQUIRED)
target_link_libraries(my_app PRIVATE OpenH264::shared)
# Use OpenH264::static to link the static library instead.
```

For pkg-config consumers such as FFmpeg:

``` shell
export PKG_CONFIG_PATH="$PWD/../cmake-arm64/install/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
pkg-config --cflags --libs openh264
pkg-config --static --libs openh264
```

`pkg-config --static` includes the dependencies needed for static linking; it
does not itself force a linker to select the static library over a shared one.

Using CMake on Windows
---------------------

The native Windows build targets x64, x86 (`Win32` in Visual Studio), and ARM64
with MSVC or clang-cl and a Windows SDK. MinGW-w64 GCC is also supported for
x64 and x86, using its own Windows headers and runtime libraries. Windows
requires CMake 3.25 or newer; macOS still requires only CMake 3.20.
ARM32, ARM64EC, and LLVM-MinGW are not supported by this CMake build.

- x64 and x86 require NASM on `PATH`, or set `OPENH264_NASM_EXECUTABLE`.
  The upstream assembly is built as `win64` or `win32`, with the corresponding
  Windows calling convention and runtime CPU feature detection.
- ARM64 requires LLVM's `clang` assembler driver on `PATH`, installed with LLVM
  or Visual Studio's C++ Clang tools, or set `OPENH264_CLANG_EXECUTABLE` to
  `clang.exe`. C/C++ can still be compiled with MSVC. Clang directly assembles
  the upstream NEON sources as ARM64 COFF; no Makefile or gas-preprocessor is used.

From a Windows terminal with Visual Studio and its C++ tools installed:

``` powershell
# Obtain the upstream test dependency if gtest is not already present.
git clone --depth 1 --branch v1.15.2 https://github.com/google/googletest.git gtest

cmake -S . -B ../cmake-windows-x64 -G "Visual Studio 17 2022" -A x64 `
  -DBUILD_TESTING=ON -DOPENH264_BUILD_UNIT_TESTS=ON
cmake --build ../cmake-windows-x64 --config Debug --parallel 4
ctest --test-dir ../cmake-windows-x64 -C Debug --output-on-failure
cmake --install ../cmake-windows-x64 --config Debug --prefix ../install-windows-x64-debug
```

For a newer Visual Studio, choose its generator from `cmake --help`. Use `-A Win32`
or `-A ARM64` and separate build/install directories for the other architectures.
Building ARM64 on an x64 Windows host is a cross-build: running its tests requires
Windows ARM64. macOS cannot run the Windows binaries through Rosetta.

The library targets and console/UT switches are the same as on macOS.
For a library-only build, set `BUILD_TESTING`, `OPENH264_BUILD_CONSOLE`, and
`OPENH264_BUILD_UNIT_TESTS` to `OFF`. Debug and Release both keep assembly enabled.

| Installed MSVC/clang-cl artifact | Purpose |
| --- | --- |
| `lib/openh264.lib` | Static library |
| `bin/openh264.dll` | Shared library with the original public exports and version resource |
| `lib/openh264_dll.lib` | DLL import library, deliberately distinct from the static library |
| `bin/openh264.pdb` | DLL debug symbols for Debug and RelWithDebInfo |
| `bin/h264enc.exe`, `bin/h264dec.exe` | Original console tools, when enabled |
| `include/wels/`, `lib/cmake/OpenH264/` | Public headers and relocatable CMake package |

The default MSVC runtime is `/MD` for Release and `/MDd` for Debug. Override it
with the standard `CMAKE_MSVC_RUNTIME_LIBRARY` variable if needed, and use a
matching runtime in consuming projects. Compiler debug information defaults to
embedded `/Z7`, so installed static libraries do not require separate compiler
PDB files. A local GoogleTest checkout uses the same runtime policy.

`OpenH264::shared` carries both DLL and import-library paths; `OpenH264::static`
selects the real static library. On Windows, `openh264.pc` selects the import
library and `openh264-static.pc` selects the static library. Neither contains
the macOS `-lc++` dependency.

For Visual Studio debugging, select `h264enc`, `h264dec`, or `codec_unittest` as
the startup project and provide console arguments or a `--gtest_filter`.
The console and UT debugger working directory is the source directory so
`res/` and `testbin/` resolve correctly.

### MinGW-w64 GCC

CMake detects `MINGW` from the compiler's Windows GNU ABI. The target architecture
is checked using compiler predefined macros, not the host processor or generator
name. NASM uses the same upstream Win32/Win64 assembly rules as the MSVC build.
GNU builds do not receive MSVC flags or Apple's `-stdlib=libc++`.

For x64, use an MSYS2 **UCRT64** terminal:

``` shell
pacman -S --needed git nasm mingw-w64-ucrt-x86_64-gcc \
  mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja \
  mingw-w64-ucrt-x86_64-pkgconf

# Obtain the test dependency if gtest is not already present.
git clone --depth 1 --branch v1.15.2 https://github.com/google/googletest.git gtest

cmake -S . -B ../cmake-mingw-x64 -G Ninja \
  -DCMAKE_C_COMPILER=gcc -DCMAKE_CXX_COMPILER=g++ \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON -DOPENH264_BUILD_UNIT_TESTS=ON \
  -DCMAKE_INSTALL_PREFIX="$PWD/../install-mingw-x64"
cmake --build ../cmake-mingw-x64 --parallel 4
ctest --test-dir ../cmake-mingw-x64 --output-on-failure
cmake --install ../cmake-mingw-x64
```

For x86, use the **MINGW32** environment and its `mingw-w64-i686-gcc` and
`mingw-w64-i686-pkgconf` packages. MSYS2 considers MINGW32 a legacy environment.
CMake and Ninja are host tools and can be 64-bit even when the target compiler
is 32-bit. For example, use `/ucrt64/bin/cmake` and `/ucrt64/bin/ninja.exe` with
explicit compiler paths such as `/mingw32/bin/gcc.exe` and `/mingw32/bin/g++.exe`.
Use separate build/install directories for each architecture and CRT.

| Installed MinGW artifact | Purpose |
| --- | --- |
| `lib/libopenh264.a` | Static implementation library |
| `bin/libopenh264.dll` | Shared implementation library |
| `lib/libopenh264_dll.dll.a` | DLL import archive, distinct from the static archive |
| `bin/h264enc.exe`, `bin/h264dec.exe` | Original console tools |

The exported CMake targets work with C-only as well as C++ consumers. The
`openh264-static.pc` metadata includes the GCC C++ runtime and thread dependencies
for `pkg-config --static --libs openh264-static`; `openh264.pc` selects the DLL
import archive. Debug information uses the GNU toolchain's format rather than PDB.

MinGW binaries may also require toolchain runtime DLLs such as `libstdc++-6.dll`,
`libgcc_s_*-1.dll`, and `libwinpthread-1.dll`. Keep the matching toolchain `bin/`
directory on `PATH` when running tests, or deploy the required runtimes with
your application. These third-party runtime DLLs are not bundled by this project.
UCRT64, MINGW32, and MSVC objects/static libraries must not be mixed.

### Windows validation

[Windows CMake CI](.github/workflows/cmake-windows.yml) covers x64, Win32, and
ARM64 in Debug and Release on Windows runners. It builds the generated Visual
Studio solution, runs the codec/console/UT tests, installs the package, and builds
independent [C/C++ consumers](test/cmake/consumer). Those consumers execute real
codec calls through both static and shared libraries. A Windows-specific check
uses `dumpbin` to validate the DLL architecture, all public exports, the import
library, and the consumers' actual DLL dependencies. Installed artifacts and
failure diagnostics are uploaded separately for each architecture/configuration.

[MinGW CMake CI](.github/workflows/cmake-mingw.yml) adds GCC x64/UCRT64 and
x86/MINGW32 Debug/Release jobs on Windows. It runs the original tests, relocates
the installed package, and builds C/C++ and pkg-config consumers. GNU `objdump`
and `nm` validate PE architecture, DLL exports, import-library symbols, absence
of an MSYS/Cygwin runtime dependency, and the actual static/shared link modes.
The installed console tools also perform a real file encode/decode round-trip.

The installed-consumer check can also be run manually:

``` powershell
cmake -S test/cmake/consumer -B ../consumer-windows-x64 `
  -G "Visual Studio 17 2022" -A x64 `
  "-DCMAKE_PREFIX_PATH=$PWD/../install-windows-x64-debug"
cmake --build ../consumer-windows-x64 --config Debug --parallel 4
ctest --test-dir ../consumer-windows-x64 -C Debug --output-on-failure
```

Using CMake on Linux
--------------------

The native Linux build supports GCC and Clang (with the default libstdc++ runtime)
on x86_64, x86, ARM64/AArch64, and ARM32/ARMv7. It requires CMake 3.20 or newer.
NASM is required for x86/x86_64; ARM uses the compiler's assembler and the upstream
NEON sources.
Both Debug and Release preserve architecture-specific assembly and CPU dispatch.
The compiler target, including `-m32`, determines the architecture, not the host.
Other Linux architectures are not yet supported by this CMake build.

Example for Debian/Ubuntu on x86_64:

``` shell
sudo apt-get install build-essential cmake ninja-build nasm pkg-config
# Clone the test dependency only if gtest is not already present.
git clone --depth 1 --branch v1.15.2 https://github.com/google/googletest.git gtest
cmake -S . -B ../cmake-linux-x64 -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DOPENH264_BUILD_UNIT_TESTS=ON \
  -DCMAKE_INSTALL_PREFIX="$PWD/../install-linux-x64"
cmake --build ../cmake-linux-x64 --parallel 4
ctest --test-dir ../cmake-linux-x64 --output-on-failure
cmake --install ../cmake-linux-x64
```

Use `-G "Unix Makefiles"` for Makefiles. To select Clang, install it and specify
`-DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++` in a fresh build directory.
For 32-bit x86 on an x86_64 Debian/Ubuntu host, install `g++-multilib` and pass
`-DCMAKE_C_FLAGS=-m32 -DCMAKE_CXX_FLAGS=-m32`; the x86 NASM code is built as PIC.
On an ARM64 host the same commands select ARM64 automatically, without NASM.
Cross-compiling to ARM64 requires a normal CMake toolchain file and target
sysroot; running its tests also requires an ARM64 machine or a configured emulator.

The library, console, and UT options are the same as on the other platforms.
The installation contains `libopenh264.a`, `libopenh264.so.2.7.0` with SONAME
`libopenh264.so.8` and corresponding symlinks, headers, CMake package exports,
and pkg-config metadata. `GNUInstallDirs` controls `lib` versus `lib64` or
multiarch directories. Use different build/install directories per architecture.
Installed CMake targets propagate the static library's thread, math, and C++
runtime dependencies. For non-CMake static consumers, use
`pkg-config --static --cflags --libs openh264` and explicitly select the `.a`
when both library variants are present; `--static` supplies dependencies but does
not force the linker to choose a static OpenH264 library.

### Linux CI validation

[Linux CMake CI](.github/workflows/cmake-linux.yml) runs x86_64 and x86 multilib
on `ubuntu-24.04`, and ARM64 natively on `ubuntu-24.04-arm`. GCC/Ninja and
Clang/Makefiles each cover Debug and Release, for twelve jobs. They build and run
the original unit and console tests, relocate the installation, and execute
C/C++ and pkg-config static/shared consumers. ELF checks verify architecture,
SONAME, symlinks, exports, link modes, and absence of text relocations/executable
stacks. Uploaded tar archives preserve the library symlinks.

[Linux ARM32 CI](.github/workflows/cmake-linux-arm32.yml) cross-builds ARMv7
hard-float libraries with GCC and Clang in Debug and Release on ARM64 Linux
hosts, then runs selected original API/codec/SIMD tests and installed consumers
through QEMU's Cortex-A15 model. A dedicated check invokes a NEON assembly
routine directly, so passing cannot merely mean CPU dispatch selected pure C.
The remaining original tests are compiled and discoverable but are not all run
in this cross-emulated matrix. ELF checks include ARM32, hard-float ABI, NEON
attributes and the existing SONAME/PIC/linkage assertions. This is QEMU coverage,
not physical ARM32 hardware validation.

### Linux ARM32 / ARMv7

The ARM32 entry detects `__arm__`, defines `HAVE_NEON`, and compiles the original
17 ARM assembly sources with ARMv7-A/NEON enabled. It targets ARMv7 processors
with NEON; ARMv5/ARMv6 and non-NEON CPUs are outside this build configuration.
The compiler/toolchain determines the float ABI; the library does not override
it with a global `-mfloat-abi` flag. Native ARMv7 builds use the normal Linux
commands above.

For a Debian/Ubuntu cross-build using the hard-float ABI:

``` shell
sudo apt-get install cmake ninja-build g++-arm-linux-gnueabihf qemu-user pkg-config
cmake -S . -B ../cmake-linux-arm32 -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/linux-armv7-gnueabihf.cmake \
  -DCMAKE_BUILD_TYPE=Release -DOPENH264_BUILD_UNIT_TESTS=ON \
  '-DCMAKE_CROSSCOMPILING_EMULATOR=qemu-arm;-cpu;cortex-a15;-L;/usr/arm-linux-gnueabihf' \
  -DCMAKE_INSTALL_PREFIX="$PWD/../install-linux-arm32"
cmake --build ../cmake-linux-arm32 --parallel 4
ctest --test-dir ../cmake-linux-arm32 --output-on-failure
cmake --install ../cmake-linux-arm32
```

As with other architectures, enabling unit tests requires the GoogleTest checkout
described above. For Clang, install Clang and pass `-DCMAKE_C_COMPILER=clang
-DCMAKE_CXX_COMPILER=clang++` in a new build directory; the GCC cross packages
still supply the target headers and runtime libraries. For a different sysroot
or soft-float ABI, provide your own CMake toolchain instead of the armhf example.
No emulator is needed just to compile/install; it is required to run ARM binaries
on a non-ARM32 host. Console round-trip tests, smoke tests and GoogleTest discovery
use `CMAKE_CROSSCOMPILING_EMULATOR`. QEMU verification is not ARM32 hardware or
performance validation; its view of `/proc/cpuinfo` can differ from a real device.

Using CMake on Android
---------------------

The native Android build supports `armeabi-v7a` (ARMv7 with NEON),
`arm64-v8a`, `x86`, and `x86_64`, using the official NDK Clang toolchain,
CMake 3.20 or newer, and API level 21 or newer. NDK r28c is the validation
baseline. The x86 ABIs also require NASM on the build host. Use a separate
build/install directory for every ABI and configuration.

The codec libraries retain the upstream `ANDROID_NDK` CPU detection and the
NDK's `sources/android/cpufeatures` implementation, with the same symbol
renaming as the Make build. Console and UT targets use their existing native
`main` entry points instead of the old JNI entry points: output goes to the
terminal and resource paths are relative to the test directory, not `/sdcard`.
No codec algorithms or original UT sources are replaced.

For a complete four-ABI Release build, first obtain GoogleTest as described
above (`make gtest-bootstrap`), then:

``` shell
export ANDROID_NDK_HOME=/path/to/android-ndk-r28c
for abi in armeabi-v7a arm64-v8a x86 x86_64; do
  build="$PWD/../cmake-android/$abi-Release"
  cmake -S . -B "$build" -G "Unix Makefiles" \
    "-DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
    "-DANDROID_ABI=$abi" -DANDROID_PLATFORM=android-21 \
    -DANDROID_STL=c++_shared -DCMAKE_BUILD_TYPE=Release \
    -DOPENH264_BUILD_CONSOLE=ON -DBUILD_TESTING=ON \
    -DOPENH264_BUILD_UNIT_TESTS=ON \
    "-DCMAKE_INSTALL_PREFIX=$build/install" -DCMAKE_INSTALL_LIBDIR=lib
  cmake --build "$build" --target android_test_bundle --parallel 4
  cmake --install "$build"
done
```

For Debug, replace `Release` with `Debug` in both the directory and
`CMAKE_BUILD_TYPE`. The normal build also works with Ninja when installed.
The NDK's recommended default toolchain mode is used; do not set
`ANDROID_USE_LEGACY_TOOLCHAIN_FILE=OFF`.

Android builds provide both linkage variants:

| Component | Static OpenH264 | Shared OpenH264 |
| --- | --- | --- |
| Library | `libopenh264.a` | `libopenh264.so` |
| Encoder | `h264enc` | `h264enc_shared` |
| Decoder | `h264dec` | `h264dec_shared` |
| Smoke | `openh264_static_smoke` | `openh264_shared_smoke` |
| Full upstream UT | `codec_unittest` | `codec_unittest_shared` |

The shared library deliberately has the unversioned SONAME `libopenh264.so`,
as expected by Android APK packaging, rather than Linux's `.so.8` naming.
ELF shared-library load segments use at least 16 KB alignment. CMake exports
(`OpenH264::static` and `OpenH264::shared`), public headers, pkg-config metadata
and the four console programs are installed. Match the ABI, minimum API and
C++ runtime in consuming projects. For cross-platform `find_package`, set
both `CMAKE_PREFIX_PATH` and `CMAKE_FIND_ROOT_PATH` to the target installation.

Static/shared above refers to OpenH264, not the C++ runtime. Both
`ANDROID_STL=c++_static` (the NDK default) and `c++_shared` are supported.
Prefer `c++_shared` when several C++ shared libraries share one process, and
package the matching NDK `libc++_shared.so` with the app. The test bundle copies
this runtime automatically when needed; the library installation does not.
For a CMake C API consumer using `c++_static`, enable the CXX language and let
CMake select the C++ linker for `OpenH264::static`; forcing the C linker can
make CMake's implicit `-lc++` select the shared runtime despite the NDK's
`-static-libstdc++` option. The API source itself can remain C.

### Running the Android tests

Android binaries cannot run directly on the macOS/Windows/Linux build host.
`android_test_bundle` requires all three console/testing/UT switches above and
creates `android-tests/Release/` with the executables, shared libraries, original
`res/` fixtures and a portable shell runner. Use an emulator or device whose
`ro.product.cpu.abilist` includes the chosen ABI and whose API level is at least
the build's `ANDROID_PLATFORM`:

``` shell
abi=arm64-v8a
build="$PWD/../cmake-android/$abi-Release"
export ANDROID_SERIAL=emulator-5554
adb -s "$ANDROID_SERIAL" shell getprop ro.product.cpu.abilist
adb -s "$ANDROID_SERIAL" shell getprop ro.build.version.sdk
remote="/data/local/tmp/openh264-$(date +%s)-$$"
adb -s "$ANDROID_SERIAL" shell "mkdir '$remote'"
adb -s "$ANDROID_SERIAL" push "$build/android-tests/Release/." "$remote/"
adb -s "$ANDROID_SERIAL" shell "sh '$remote/run-tests.sh'"
adb -s "$ANDROID_SERIAL" pull "$remote/ut-static.xml" "$build/ut-static.xml"
adb -s "$ANDROID_SERIAL" pull "$remote/ut-shared.xml" "$build/ut-shared.xml"
```

The runner executes both full enabled UT suites with a fixed random seed,
both 16-frame API smoke tests, and both original console round trips. Console
checks require a nonempty H.264 stream and exactly four 160x96 I420 frames
(92,160 bytes) after decoding. Original `DISABLED_` tests remain disabled.
Inspect the XML reports and remove only the test directory created above when
finished. This is native library/console testing, not a migration of the legacy
Java demo APKs or a physical-device performance test. CTest discovery remains
available for users supplying a suitable `CMAKE_CROSSCOMPILING_EMULATOR`; do not
invoke host CTest on Android executables without a target runner.

### Android CI validation

[Android CMake CI](.github/workflows/cmake-android.yml) builds all four ABIs in
Debug and Release with NDK r28c and shared libc++; an extra x86_64 Release case
checks the NDK-default static libc++ mode. Every job compiles all original UT
sources and runs the full enabled suites, console round trips and smoke tests
with both static and shared OpenH264. It also relocates the installation and
builds/runs independent C, C++ and pkg-config consumers in both link modes.
ARMv7 additionally executes an original NEON assembly routine directly.

Runtime checks use digest-pinned cross-rs containers containing Android/Bionic
userspace. ARM64 and Intel targets execute natively on matching Linux runners;
ARMv7 uses QEMU user-mode emulation. Each program gets a fresh container/PID
namespace. They execute the NDK-built Android ELF files with their Android
linker and Bionic, not host/glibc substitutes. This is not a complete Android system
emulator, JNI/Java integration, physical-device or performance coverage; the
same test bundle can also run through `adb` on a matching Android runtime.
Containers have no network access while executing tests, and use the matching
libc++ runtime from the NDK used to build the binaries.
They retain a pinned Docker default seccomp profile plus one narrowly scoped
rule for QEMU's sign-extended, read-only `personality(0xffffffff)` query, which
32-bit Bionic performs at startup. No privileged container or unconfined
seccomp mode is used.

Artifact checks require the correct ELF architecture and Android interpreter,
an unversioned SONAME, 16 KB library load alignment, no text relocations or
executable stack, namespaced NDK cpu-features, public API exports, and actual
static/shared linkage of every UT/console/smoke/consumer binary. Each job uploads
the installed libraries/consoles and both complete GoogleTest XML reports.

Using CMake on iOS
------------------

Modern iOS device ARM64 and simulator ARM64/x86_64 builds require full Xcode,
the corresponding SDK, and CMake 3.20 or newer. Use a separate build and install
directory for each SDK/architecture. An ARM64 simulator library cannot be used
as an ARM64 device library. ARM32, Catalyst, and multi-architecture builds in a
single directory are not supported. ARM64 keeps NEON enabled; x86_64 simulator
builds require NASM.

From the source directory, build device libraries without a signing identity:

``` shell
cmake -S . -B ../cmake-ios-device -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../install-ios-device"
cmake --build ../cmake-ios-device --config Release --parallel 4
cmake --install ../cmake-ios-device --config Release
```

For the simulator:

``` shell
cmake -S . -B ../cmake-ios-simulator-arm64 -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphonesimulator \
  -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 \
  -DCMAKE_INSTALL_PREFIX="$PWD/../install-ios-simulator-arm64"
cmake --build ../cmake-ios-simulator-arm64 --config Debug --parallel 4
cmake --install ../cmake-ios-simulator-arm64 --config Debug
```

Use `x86_64` and separate directories for an Intel simulator. Choose a deployment
target supported by your installed SDK. Do not switch a configured build tree
between device and simulator SDKs. Unix Makefiles can also build the libraries.

Installation provides:

- `lib/libopenh264.a`, selected by `OpenH264::static`.
- `lib/openh264.framework`, a dynamic framework selected by `OpenH264::shared`,
  with public headers and an `@rpath` framework install name.
- `include/wels/` headers, CMake package exports, and pkg-config metadata.
  `openh264.pc` selects the framework; `openh264-static.pc` selects the archive
  (use `pkg-config --static` for its C++ runtime dependencies).

The default build is library-only. `BUILD_TESTING` and
`OPENH264_BUILD_UNIT_TESTS` must remain `OFF` on iOS; the desktop test suite
has not been ported to an iOS application.
Frameworks are built unsigned; the consuming application must embed and sign
the dynamic framework for device deployment. Building a device library does
not validate execution on an actual device.

### Upstream iOS console tools

Set `OPENH264_BUILD_CONSOLE=ON` to build the original encoder and decoder as
unsigned, statically linked `h264enc.app` and `h264dec.app` bundles. Installation
places them under `bin/`. Their small C++ entry points forward arguments and
exit status to the upstream `EncMain` and `DecMain`; parameter parsing, config
files, file I/O and codec logic are unchanged. These are headless console
applications, not UIKit demos or camera applications.

For example, enable them in the simulator build above:

``` shell
cmake -S . -B ../cmake-ios-simulator-arm64 -DOPENH264_BUILD_CONSOLE=ON
cmake --build ../cmake-ios-simulator-arm64 --config Debug --parallel 4
cmake --install ../cmake-ios-simulator-arm64 --config Debug
```

On a booted simulator matching the build architecture, ad-hoc sign both bundles
and run their executables with `xcrun simctl spawn`. No paid developer account is
needed. Use absolute input/config/output paths; outputs must be writable. For
these simulator-spawned programs, paths can point to files on the host Mac.
Config files containing relative paths still require the corresponding working
directory, just as with the desktop tools.

The existing console round-trip check can drive the simulator executables:

``` shell
prefix="$PWD/../install-ios-simulator-arm64"
# Set UDID to the identifier of your booted, matching iOS simulator.
codesign --force --sign - --timestamp=none "$prefix/bin/h264enc.app"
codesign --force --sign - --timestamp=none "$prefix/bin/h264dec.app"
cmake "-DENCODER=$prefix/bin/h264enc.app/h264enc" \
  "-DDECODER=$prefix/bin/h264dec.app/h264dec" \
  "-DINPUT=$PWD/res/CiscoVT2people_160x96_6fps.yuv" \
  "-DOUTPUT_DIR=$PWD/../ios-console-output" \
  "-DEMULATOR=/usr/bin/xcrun;simctl;spawn;${UDID:?Set UDID first}" \
  -P test/cmake/console_roundtrip.cmake
```

This encodes and decodes four original 160x96 I420 resource frames and checks
the bitstream is nonempty and the decoded output is exactly 92,160 bytes.
Device builds provide the same console entry points, but are not directly
launchable as interactive terminal tools on an iPhone: device execution needs
signing/provisioning and an app integration supplying arguments and sandbox paths.

For distribution, package separately built device and simulator libraries with
`xcodebuild -create-xcframework`, passing each archive and its installed headers
(or each dynamic framework). This packaging step is separate from the CMake
build; do not combine device and simulator slices with `lipo`.

### iOS CI validation

[iOS CMake CI](.github/workflows/cmake-ios.yml) builds device ARM64 and simulator
ARM64/x86_64 in Debug and Release using Xcode, with the upstream console apps
enabled. It relocates the installation and
builds independent C/C++ static and framework consumer applications, with the
target prefix also set in `CMAKE_FIND_ROOT_PATH` for cross-platform package lookup.
Artifact checks verify CPU architecture, device versus simulator platform load
commands (including both console apps), framework headers/exports, and actual
framework linkage/embedding. Set `OPENH264_IOS_CONSOLE_PREFIX` when configuring
the consumer project to include the installed console apps in its artifact checks.

Simulator jobs create an isolated simulator, execute all four consumer binaries
(including real encode/decode round-trips), and run the original console encoder
and decoder on four 160x96 frames from the repository's YUV resource. The existing
console round-trip check verifies a nonempty H.264 stream and exactly 92,160 bytes
of decoded I420 data. The simulator and temporary output files are then removed.
The harness uses Node.js to select an installed runtime and ad-hoc signs
only its test bundles. Device jobs compile/link but do not run on hardware or
require provisioning. These smoke checks do not constitute the full upstream
iOS application/GoogleTest suite or App Store validation.

The simulator runner accepts an optional second argument containing the console
installation prefix; without it, the original four consumer tests are unchanged.
By default it selects the newest available standard iOS runtime. To select an
already installed version explicitly (for example, if a newer runtime fails
during simulator initialization):

``` shell
OPENH264_IOS_RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-26-2 \
  bash test/cmake/ios/run-simulator.sh \
  ../cmake-ios-consumer-arm64/Debug/apps.txt ../install-ios-simulator-arm64
```

The consumer apps must have been built first. An unavailable requested runtime
is an error, not a silent fallback to another version.

Using the Source
----------------
- `codec` - encoder, decoder, console (test app), build (makefile, vcproj)
- `build` - scripts for Makefile build system
- `test` - GTest unittest files
- `testbin` - autobuild scripts, test app config files
- `res` - yuv and bitstream test files

Known Issues
------------
See the issue tracker on https://github.com/cisco/openh264/issues
- Encoder errors when resolution exceeds 3840x2160
- Encoder errors when compressed frame size exceeds half uncompressed size
- Decoder errors when compressed frame size exceeds 1MB
- Encoder RC requires frame skipping to be enabled to hit the target bitrate,
  if frame skipping is disabled the target bitrate may be exceeded

License
-------
BSD, see `LICENSE` file for details.
