cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

set(BINARY_NAME "herrcht_client")

# Configura o Flutter (define FLUTTER_MANAGED_DIR, apply_standard_settings, flutter_assemble, etc.)
add_subdirectory(flutter)

add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
)

apply_standard_settings(${BINARY_NAME})

set_target_properties(${BINARY_NAME} PROPERTIES
  VS_DPI_AWARE "PerMonitor"
)

add_dependencies(${BINARY_NAME} flutter_assemble)

target_link_libraries(${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
target_link_libraries(${BINARY_NAME} PRIVATE "dwmapi.lib")

target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")

# Injeta versão do Flutter em VS_VERSION_INFO (Runner.rc)
if(DEFINED FLUTTER_VERSION)
  set(_ver_clean "${FLUTTER_VERSION}")
  string(REGEX REPLACE "\\+.*$" "" _ver_name "${_ver_clean}")
  string(REGEX MATCH "\\+([0-9]+)$" _ver_build_match "${_ver_clean}")
  if(CMAKE_MATCH_1)
    set(_ver_build "${CMAKE_MATCH_1}")
  else()
    set(_ver_build "0")
  endif()

  string(REPLACE "." ";" _ver_parts "${_ver_name}")
  list(LENGTH _ver_parts _ver_len)
  list(GET _ver_parts 0 _ver_major)
  if(_ver_len GREATER 1)
    list(GET _ver_parts 1 _ver_minor)
  else()
    set(_ver_minor "0")
  endif()
  if(_ver_len GREATER 2)
    list(GET _ver_parts 2 _ver_patch)
  else()
    set(_ver_patch "0")
  endif()

  target_compile_definitions(${BINARY_NAME} PRIVATE
    "FLUTTER_VERSION=\"${FLUTTER_VERSION}\""
    "FLUTTER_VERSION_MAJOR=${_ver_major}"
    "FLUTTER_VERSION_MINOR=${_ver_minor}"
    "FLUTTER_VERSION_PATCH=${_ver_patch}"
    "FLUTTER_VERSION_BUILD=${_ver_build}"
  )
endif()