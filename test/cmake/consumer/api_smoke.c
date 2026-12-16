#include <wels/codec_api.h>
#include <stdio.h>

int main(void) {
  ISVCEncoder* encoder = NULL;
  ISVCDecoder* decoder = NULL;
  if (WelsCreateSVCEncoder(&encoder) != 0 || !encoder) {
    fprintf(stderr, "Installed C API: could not create encoder\n");
    return 1;
  }
  if (WelsCreateDecoder(&decoder) != 0 || !decoder) {
    fprintf(stderr, "Installed C API: could not create decoder\n");
    WelsDestroySVCEncoder(encoder);
    return 1;
  }
  WelsDestroyDecoder(decoder);
  WelsDestroySVCEncoder(encoder);
  puts("Installed OpenH264 C API linked and ran successfully.");
  return 0;
}
