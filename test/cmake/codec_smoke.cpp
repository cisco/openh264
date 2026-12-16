#include <wels/codec_api.h>

#include <cstdio>
#include <cstdlib>
#include <memory>
#include <vector>

namespace {

bool Check(bool success, const char* operation) {
  if (!success)
    std::fprintf(stderr, "OpenH264 smoke test failed: %s\n", operation);
  return success;
}

bool RoundTrip(int width, int height) {
  ISVCEncoder* encoder_ptr = nullptr;
  if (!Check(WelsCreateSVCEncoder(&encoder_ptr) == 0 && encoder_ptr,
             "create encoder"))
    return false;
  std::unique_ptr<ISVCEncoder, decltype(&WelsDestroySVCEncoder)>
      encoder(encoder_ptr, WelsDestroySVCEncoder);

  ISVCDecoder* decoder_ptr = nullptr;
  if (!Check(WelsCreateDecoder(&decoder_ptr) == 0 && decoder_ptr,
             "create decoder"))
    return false;
  std::unique_ptr<ISVCDecoder, decltype(&WelsDestroyDecoder)>
      decoder(decoder_ptr, WelsDestroyDecoder);

  SEncParamBase parameters = {};
  parameters.iUsageType = CAMERA_VIDEO_REAL_TIME;
  parameters.iPicWidth = width;
  parameters.iPicHeight = height;
  parameters.iTargetBitrate = 1000000;
  parameters.iRCMode = RC_OFF_MODE;
  parameters.fMaxFrameRate = 30.0f;
  if (!Check(encoder->Initialize(&parameters) == 0, "initialize encoder"))
    return false;

  SDecodingParam decoding = {};
  decoding.sVideoProperty.eVideoBsType = VIDEO_BITSTREAM_AVC;
  if (!Check(decoder->Initialize(&decoding) == 0, "initialize decoder"))
    return false;

  std::vector<unsigned char> image(width * height * 3 / 2, 128);
  SSourcePicture picture = {};
  picture.iColorFormat = videoFormatI420;
  picture.iPicWidth = width;
  picture.iPicHeight = height;
  picture.iStride[0] = width;
  picture.iStride[1] = picture.iStride[2] = width / 2;
  picture.pData[0] = image.data();
  picture.pData[1] = image.data() + width * height;
  picture.pData[2] = image.data() + width * height * 5 / 4;

  for (int frame = 0; frame < 8; ++frame) {
    for (int row = 0; row < height; ++row)
      for (int col = 0; col < width; ++col)
        image[row * width + col] = 16 + (row + col + frame * 4) % 220;
    picture.uiTimeStamp = frame * 1000 / 30;

    SFrameBSInfo encoded = {};
    if (!Check(encoder->EncodeFrame(&picture, &encoded) == 0 &&
               encoded.eFrameType != videoFrameTypeSkip, "encode frame"))
      return false;

    std::vector<unsigned char> bitstream;
    for (int layer = 0; layer < encoded.iLayerNum; ++layer) {
      const SLayerBSInfo& info = encoded.sLayerInfo[layer];
      int length = 0;
      for (int nal = 0; nal < info.iNalCount; ++nal)
        length += info.pNalLengthInByte[nal];
      if (!Check(length > 0 && info.pBsBuf, "encoded NAL units"))
        return false;
      bitstream.insert(bitstream.end(), info.pBsBuf, info.pBsBuf + length);
    }
    if (!Check(!bitstream.empty(), "nonempty bitstream"))
      return false;

    unsigned char* planes[3] = {};
    SBufferInfo decoded = {};
    if (!Check(decoder->DecodeFrameNoDelay(bitstream.data(),
               static_cast<int>(bitstream.size()), planes, &decoded) == dsErrorFree,
               "decode frame"))
      return false;
    if (!Check(decoded.iBufferStatus == 1 && planes[0] && planes[1] && planes[2] &&
               decoded.UsrData.sSystemBuffer.iWidth == width &&
               decoded.UsrData.sSystemBuffer.iHeight == height &&
               decoded.UsrData.sSystemBuffer.iFormat == videoFormatI420 &&
               decoded.UsrData.sSystemBuffer.iStride[0] >= width,
               "decoded frame layout"))
      return false;

    int error = 0;
    for (int row = 0; row < height; ++row)
      for (int col = 0; col < width; ++col)
        error += std::abs(image[row * width + col] -
                         planes[0][row * decoded.UsrData.sSystemBuffer.iStride[0] + col]);
    // Encoding is lossy; allow a generous mean luma error rather than exact equality.
    if (!Check(error <= width * height * 12, "decoded image content"))
      return false;
  }

  return Check(encoder->Uninitialize() == 0, "uninitialize encoder") &&
         Check(decoder->Uninitialize() == 0, "uninitialize decoder");
}

}  // namespace

int main() {
  if (!RoundTrip(64, 64) || !RoundTrip(160, 96))
    return 1;
  std::puts("Encoded and decoded 16 frames at two resolutions.");
  return 0;
}
