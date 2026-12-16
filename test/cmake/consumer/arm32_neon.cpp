#include <cstdint>
#include <cstdio>
#include <cstring>

extern "C" void WelsCopy8x8_neon(uint8_t* dst, int32_t dst_stride,
                                uint8_t* src, int32_t src_stride);

int main() {
  alignas(16) uint8_t source[8 * 16];
  alignas(16) uint8_t destination[8 * 16];
  for (int i = 0; i < 8 * 16; ++i)
    source[i] = static_cast<uint8_t>(i);
  std::memset(destination, 0xee, sizeof(destination));
  // Call the real assembly symbol without relying on /proc/cpuinfo-based dispatch.
  WelsCopy8x8_neon(destination, 16, source, 16);
  for (int row = 0; row < 8; ++row) {
    for (int col = 0; col < 16; ++col) {
      const uint8_t expected = col < 8 ? source[row * 16 + col] : 0xee;
      if (destination[row * 16 + col] != expected) {
        std::fprintf(stderr, "ARM32 NEON copy failed at row %d column %d\n", row, col);
        return 1;
      }
    }
  }
  std::puts("Executed the ARM32 NEON copy implementation successfully.");
  return 0;
}
