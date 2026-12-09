# FindStb.cmake — locate the stb single-header image library.
#
# # Why this module exists
#
# `find_package(Stb QUIET)` in src/imageviewer/CMakeLists.txt could never succeed
# on a Debian/Ubuntu host. CMake ships no FindStb, and the Debian `libstb-dev`
# package installs headers only:
#
#   /usr/include/stb/stb_image.h
#
# with no `StbConfig.cmake` anywhere under /usr. So the ImageLoaderStb plugin was
# always "skipped (stb not found)" on Linux CI, which is exactly the silent
# coverage hole the Jenkinsfile prints configured plugins to expose — the ABI
# suite still passed, just with one fewer loader in it. Found by configuring
# ImageViewer inside the Jenkins image, not by reading the CMake.
#
# # What it sets
#
#   Stb_FOUND        TRUE when the header was located
#   Stb_INCLUDE_DIR  the directory to add for `#include <stb_image.h>`
#
# The plugin target consumes `${Stb_INCLUDE_DIR}` directly, so no imported
# target is created. stb is header-only: there is nothing to link.
#
# # Search order
#
# Both layouts are real and both are searched:
#   <prefix>/include/stb/stb_image.h   Debian libstb-dev, Arch stb
#   <prefix>/include/stb_image.h       hand-vendored / vcpkg style
#
# `pkg_check_modules` is not used: no stb package publishes a .pc file on any
# distribution this project builds on.

find_path(Stb_INCLUDE_DIR
    NAMES stb/stb_image.h stb_image.h
    PATHS
        /usr/include
        /usr/local/include
        ${CMAKE_INSTALL_PREFIX}/include
    DOC "Directory containing stb_image.h (or stb/stb_image.h)"
)

include(FindPackageHandleStandardArgs)
# No FAIL_MESSAGE: FIND_PACKAGE_HANDLE_STANDARD_ARGS flattens its arguments into a
# list, so a semicolon inside a quoted message is read as an argument separator
# and the tail of the string is re-parsed as a keyword --
#   Unknown keywords given to FIND_PACKAGE_HANDLE_STANDARD_ARGS(): " install ..."
# The default message already names Stb_INCLUDE_DIR and this module's own
# DOC string says what to install.
find_package_handle_standard_args(Stb REQUIRED_VARS Stb_INCLUDE_DIR)

mark_as_advanced(Stb_INCLUDE_DIR)
