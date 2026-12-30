#include <gtest/gtest.h>
#include <math.h>
#include <string.h>
#include <sstream>
#include <string>
#include "cpu.h"
#include "cpu_core.h"
#include "IWelsVP.h"
#include "ScrollDetection.h"
#include "ScrollDetectionFuncs.h"
#include "utils/DataGenerator.h"

using namespace WelsVP;

#define ASSERT_MEMORY_FAIL2X(A, B)     \
  if (NULL == B) {                     \
  delete []A;\
  ASSERT_TRUE(0);                    \
  }

TEST (ScrollDetectionTest, TestScroll) {
  unsigned char* pSrc, *pRef;
  int iWidthSets[4] = {640, 1024, 1280, 1980};
  int iHeightSets[4] = {360, 768, 720, 1080};
  int iStride = 0;

  for (int i = 0; i < 4; i++) {
    int iWidth = iWidthSets[i];
    int iHeight = iHeightSets[i];
    iStride = iWidth + 16;
    pSrc = new unsigned char[iHeight * iStride];
    ASSERT_TRUE (NULL != pSrc);
    pRef = new unsigned char[iHeight * iStride];
    ASSERT_MEMORY_FAIL2X (pSrc, pRef)
    RandomPixelDataGenerator (pRef, iWidth, iHeight, iStride);

    int iMvRange = iHeight / 3;
    int iScrollMv = rand() % (iMvRange << 1) - iMvRange;
    unsigned char* pSrcTmp = pSrc;
    unsigned char* pRefTmp = pRef;

    for (int j = 0; j < iHeight; j++) {
      if ((j + iScrollMv) >= 0 && (j + iScrollMv) < iHeight)
        for (int i = 0; i < iWidth; i++) {
          memcpy (pSrcTmp , &pRefTmp[ (j + iScrollMv)*iStride], iWidth * sizeof (unsigned char));
        }
      else {
        for (int i = 0; i < iWidth; i++)
          pSrcTmp[i] = rand() % 256;
      }
      pSrcTmp += iStride;
    }


    SPixMap sSrcMap = { { 0 } };
    SPixMap sRefMap = { { 0 } };

    sSrcMap.pPixel[0] = pSrc;
    sRefMap.pPixel[0] = pRef;
    sSrcMap.iStride[0] = sRefMap.iStride[0] = iStride;
    sSrcMap.sRect.iRectWidth = sRefMap.sRect.iRectWidth = iWidth;
    sSrcMap.sRect.iRectHeight = sRefMap.sRect.iRectHeight = iHeight;

    SScrollDetectionParam sScrollDetectionResult;
    WelsMemset (&sScrollDetectionResult, 0, sizeof (sScrollDetectionResult));
    int iCoreNum = 1;
    unsigned int uiCPUFlag = WelsCPUFeatureDetect (&iCoreNum);

    CScrollDetection* pTest = new CScrollDetection (uiCPUFlag);
    int iMethodIdx = METHOD_SCROLL_DETECTION;

    pTest->Set (iMethodIdx, (&sScrollDetectionResult));
    int ret = pTest->Process (iMethodIdx, &sSrcMap, &sRefMap);
    EXPECT_EQ (ret, 0);
    pTest->Get (iMethodIdx, (&sScrollDetectionResult));

    EXPECT_EQ (sScrollDetectionResult.bScrollDetectFlag, true);
    EXPECT_EQ (sScrollDetectionResult.iScrollMvY, iScrollMv);

    delete pTest;
    delete []pSrc;
    delete []pRef;
  }
}

// Counts all colors and changes of the line.
static int32_t CheckLineReference (const uint8_t* pData, int32_t iWidth) {
  bool bSeen[256] = {false};
  int32_t iColors = 0, iChanges = 0;
  for (int32_t i = 0; i < iWidth; i++) {
    if (!bSeen[pData[i]]) {
      bSeen[pData[i]] = true;
      iColors++;
    }
    if (i > 0 && pData[i] != pData[i - 1])
      iChanges++;
  }
  if (iColors <= 1)
    return 0;
  if (iColors <= 3)
    return iChanges > 3;
  return 1;
}

// The line as "color x length" for each run, to tell which one failed.
static std::string RunsOfLine (const uint8_t* pData, int32_t iWidth) {
  std::ostringstream sRuns;
  for (int32_t i = 0; i < iWidth;) {
    int32_t iFrom = i;
    while (i < iWidth && pData[i] == pData[iFrom])
      i++;
    sRuns << (int32_t)pData[iFrom] << "x" << (i - iFrom) << " ";
  }
  return sRuns.str();
}

TEST (ScrollDetectionTest, CheckLineOfNoWidth) {
  // A picture about eight times taller than wide gives regions of no width, or less. This checks the answer; only a
  // sanitizer sees whether the function reads on past the line.
  uint8_t uiLine[2] = {1, 2};
  for (int32_t iWidth = -5; iWidth <= 1; iWidth++)
    EXPECT_EQ (CheckLineReference (uiLine, iWidth), CheckLine (uiLine, iWidth)) << "width " << iWidth;
}

TEST (ScrollDetectionTest, CheckLine) {
  uint8_t uiLine[640];
  int32_t iQualified = 0;
  const int32_t kiCases = 20000;
  for (int32_t iCase = 0; iCase < kiCases; iCase++) {
    const int32_t kiWidth = 1 + rand() % 640;
    const int32_t kiColors = 1 + rand() % 6;
    const int32_t kiLongestRun = 1 + rand() % 300;
    uint8_t uiColors[6];
    for (int32_t i = 0; i < 6; i++)
      uiColors[i] = rand() % 256;
    for (int32_t iFrom = 0; iFrom < kiWidth;) {
      int32_t iRun = 1 + rand() % kiLongestRun;
      if (iRun > kiWidth - iFrom)
        iRun = kiWidth - iFrom;
      memset (uiLine + iFrom, uiColors[rand() % kiColors], iRun);
      iFrom += iRun;
    }
    const int32_t kiExpected = CheckLineReference (uiLine, kiWidth);
    ASSERT_EQ (kiExpected, CheckLine (uiLine, kiWidth)) << "case " << iCase << ", width " << kiWidth << ", runs "
        << RunsOfLine (uiLine, kiWidth);
    iQualified += kiExpected;
  }
  // Both answers are among the cases.
  EXPECT_GT (iQualified, kiCases / 20);
  EXPECT_LT (iQualified, kiCases - kiCases / 20);
}
