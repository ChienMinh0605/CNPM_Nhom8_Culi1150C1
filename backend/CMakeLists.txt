cmake_minimum_required(VERSION 3.16)
project(dcsv_backend LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(BUILD_SERVER "Build máy chủ REST (cần Drogon)" ON)
option(BUILD_TESTS "Build unit test (GoogleTest)" OFF)

# ---- dcsv_core: logic thuần C++, không phụ thuộc Drogon, test được độc lập ----
add_library(dcsv_core
  src/utils/AccountRules.cc
  src/utils/ArtifactCode.cc
  src/utils/ContentRules.cc
  src/utils/DateTime.cc
  src/utils/Jwt.cc
  src/utils/Mail.cc
  src/utils/MediaRules.cc
  src/utils/Password.cc
  src/utils/QrPng.cc
  src/utils/VnpaySignature.cc
)
target_include_directories(dcsv_core PUBLIC src)
# OpenSSL: HMAC ký VNPay và JWT. crypt (libxcrypt của hệ điều hành): bcrypt.
find_package(OpenSSL REQUIRED)
# libqrencode + zlib: ảnh PNG mã QR gửi trong email vé (FR40).
find_package(PkgConfig REQUIRED)
pkg_check_modules(QRENCODE REQUIRED IMPORTED_TARGET libqrencode)
find_package(ZLIB REQUIRED)
target_link_libraries(dcsv_core PRIVATE OpenSSL::Crypto crypt PkgConfig::QRENCODE
  ZLIB::ZLIB)

# ---- dcsv_models: lớp Model (thực thể theo Hình 10 và DTO), chỉ cần jsoncpp ----
# Drogon tự tìm jsoncpp; tìm thêm lần nữa thì jsoncpp báo trùng target, nên
# tìm Drogon trước và chỉ tự tìm jsoncpp khi build test không có Drogon.
if(BUILD_SERVER)
  find_package(Drogon CONFIG REQUIRED)
endif()
if(NOT TARGET JsonCpp::JsonCpp)
  find_package(jsoncpp CONFIG REQUIRED)
endif()
file(GLOB MODEL_SOURCES CONFIGURE_DEPENDS src/models/*.cc)
add_library(dcsv_models ${MODEL_SOURCES})
target_link_libraries(dcsv_models PUBLIC dcsv_core JsonCpp::JsonCpp)

# ---- dcsv_server: máy chủ REST dùng Drogon ----
if(BUILD_SERVER)
  file(GLOB_RECURSE SERVER_SOURCES CONFIGURE_DEPENDS
    src/main.cc
    src/controllers/*.cc
    src/services/*.cc
    src/repositories/*.cc
    src/filters/*.cc
    src/integrations/*.cc
    src/jobs/*.cc
  )
  add_executable(dcsv_server ${SERVER_SOURCES})
  # libcurl: gửi email qua SMTP (integrations/Mailer).
  find_package(CURL REQUIRED)
  target_link_libraries(dcsv_server PRIVATE dcsv_models Drogon::Drogon CURL::libcurl)
endif()

# ---- Unit test ----
if(BUILD_TESTS)
  enable_testing()
  find_package(GTest QUIET)
  if(NOT GTest_FOUND)
    include(FetchContent)
    FetchContent_Declare(googletest
      URL https://github.com/google/googletest/archive/refs/tags/v1.15.2.tar.gz)
    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(googletest)
  endif()
  file(GLOB TEST_SOURCES CONFIGURE_DEPENDS tests/*.cc)
  add_executable(dcsv_tests ${TEST_SOURCES})
  target_link_libraries(dcsv_tests PRIVATE dcsv_models GTest::gtest_main)
  include(GoogleTest)
  gtest_discover_tests(dcsv_tests)
endif()
