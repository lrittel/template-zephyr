# Set APPLICATION_VERSION
include(${ZEPHYR_FIRMWARE_MODULE_DIR}/cmake/GenerateVersionFromGit.cmake)

configure_file(git_version.h.in include/git_version.h @ONLY)

zephyr_include_directories(${CMAKE_CURRENT_BINARY_DIR}/include)
