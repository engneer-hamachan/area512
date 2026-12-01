# The following lines of boilerplate have to be in your project's
# CMakeLists in this exact order for cmake to work correctly
cmake_minimum_required(VERSION 3.16)

option(AREA512_EXT_DISPLAY "Build for the 320x240 display with windows" OFF)
option(AREA512_CAPTFT_ILI9341 "Build the Cap TFT firmware for the ILI9341 panel instead of ST7789" OFF)
option(AREA512_TDECK "Build for the T-Deck display, keyboard and SD card" OFF)
option(AREA512_CYD "Build for the CYD boards' 320x240 touch display and SD card" OFF)
option(AREA512_CYD_ES3C28P "Build the CYD firmware for the ES3C28P pins and touch panel" OFF)
option(AREA512_CYD_2432S028 "Build the CYD firmware for the ESP32-2432S028 pins and touch panel" OFF)
option(AREA512_CYD_2432S028R "Build the ESP32-2432S028 firmware for the ILI9341 panel of the ESP32-2432S028R" OFF)
option(AREA512_CYD_2432S028RV2 "Build the ESP32-2432S028 firmware for the inverted ILI9341 panel of the ESP32-2432S028Rv2" OFF)
option(AREA512_CYD_2432S028RV3 "Build the ESP32-2432S028 firmware for the ST7789 panel of the ESP32-2432S028Rv3" OFF)

if(NOT DEFINED SDKCONFIG_DEFAULTS)
  set(SDKCONFIG_DEFAULTS "sdkconfig.defaults")
endif()

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(Area512)
