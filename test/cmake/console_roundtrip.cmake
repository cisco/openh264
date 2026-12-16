foreach(required IN ITEMS ENCODER DECODER INPUT OUTPUT_DIR)
  if(NOT DEFINED ${required})
    message(FATAL_ERROR "Missing console test argument: ${required}")
  endif()
endforeach()

if(NOT EXISTS "${INPUT}")
  message(FATAL_ERROR "Console test input does not exist: ${INPUT}")
endif()

file(MAKE_DIRECTORY "${OUTPUT_DIR}")
set(bitstream "${OUTPUT_DIR}/console.264")
set(decoded "${OUTPUT_DIR}/console.yuv")
file(REMOVE "${bitstream}" "${decoded}")

execute_process(
  COMMAND ${EMULATOR} "${ENCODER}" -org "${INPUT}" -bf "${bitstream}"
    -sw 160 -sh 96 -numl 1 -dw 0 160 -dh 0 96
    -frin 6 -frout 0 6 -numtl 1 -frms 4 -rc -1 -threadIdc 1
  RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error
)
if(NOT result STREQUAL "0" OR NOT EXISTS "${bitstream}")
  message(FATAL_ERROR "h264enc failed (${result}):\n${output}\n${error}")
endif()
file(SIZE "${bitstream}" bitstream_size)
if(bitstream_size EQUAL 0)
  message(FATAL_ERROR "h264enc produced an empty bitstream:\n${output}\n${error}")
endif()

execute_process(
  COMMAND ${EMULATOR} "${DECODER}" "${bitstream}" "${decoded}"
  RESULT_VARIABLE result OUTPUT_VARIABLE output ERROR_VARIABLE error
)
if(NOT result STREQUAL "0" OR NOT EXISTS "${decoded}")
  message(FATAL_ERROR "h264dec failed (${result}):\n${output}\n${error}")
endif()
file(SIZE "${decoded}" decoded_size)
math(EXPR expected_size "160 * 96 * 3 / 2 * 4")
if(NOT decoded_size EQUAL expected_size)
  message(FATAL_ERROR
    "Expected four 160x96 I420 frames (${expected_size} bytes), got ${decoded_size}:\n${output}\n${error}"
  )
endif()
file(REMOVE "${bitstream}" "${decoded}")
message(STATUS "Upstream console tools encoded and decoded four 160x96 frames.")
