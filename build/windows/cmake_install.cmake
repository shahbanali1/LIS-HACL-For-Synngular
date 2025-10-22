# Install script for directory: E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "$<TARGET_FILE_DIR:lis_desktop_app>")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Release")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/flutter/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/file_saver/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/flutter_window_close/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/pasteboard/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/printing/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/syncfusion_pdfviewer_windows/cmake_install.cmake")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for the subdirectory.
  include("E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/url_launcher_windows/cmake_install.cmake")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/lis_desktop_app.exe")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug" TYPE EXECUTABLE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/lis_desktop_app.exe")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/lis_desktop_app.exe")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile" TYPE EXECUTABLE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/lis_desktop_app.exe")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/lis_desktop_app.exe")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release" TYPE EXECUTABLE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/lis_desktop_app.exe")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/data/icudtl.dat")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/data" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/icudtl.dat")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data/icudtl.dat")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/icudtl.dat")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data/icudtl.dat")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/icudtl.dat")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/flutter_windows.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/flutter_windows.dll")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/flutter_windows.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/flutter_windows.dll")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/flutter_windows.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/windows/flutter/ephemeral/flutter_windows.dll")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/file_saver_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/flutter_window_close_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/pasteboard_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/printing_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/syncfusion_pdfviewer_windows_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/url_launcher_windows_plugin.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug" TYPE FILE FILES
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/file_saver/Debug/file_saver_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/flutter_window_close/Debug/flutter_window_close_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/pasteboard/Debug/pasteboard_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/printing/Debug/printing_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/syncfusion_pdfviewer_windows/Debug/syncfusion_pdfviewer_windows_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/url_launcher_windows/Debug/url_launcher_windows_plugin.dll"
      )
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/file_saver_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/flutter_window_close_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/pasteboard_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/printing_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/syncfusion_pdfviewer_windows_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/url_launcher_windows_plugin.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile" TYPE FILE FILES
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/file_saver/Profile/file_saver_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/flutter_window_close/Profile/flutter_window_close_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/pasteboard/Profile/pasteboard_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/printing/Profile/printing_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/syncfusion_pdfviewer_windows/Profile/syncfusion_pdfviewer_windows_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/url_launcher_windows/Profile/url_launcher_windows_plugin.dll"
      )
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/file_saver_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/flutter_window_close_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/pasteboard_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/printing_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/syncfusion_pdfviewer_windows_plugin.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/pdfium.dll;E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/url_launcher_windows_plugin.dll")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release" TYPE FILE FILES
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/file_saver/Release/file_saver_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/flutter_window_close/Release/flutter_window_close_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/pasteboard/Release/pasteboard_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/printing/Release/printing_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/syncfusion_pdfviewer_windows/Release/syncfusion_pdfviewer_windows_plugin.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src/bin/pdfium.dll"
      "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/plugins/url_launcher_windows/Release/url_launcher_windows_plugin.dll"
      )
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    
  file(REMOVE_RECURSE "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/data/flutter_assets")
  
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    
  file(REMOVE_RECURSE "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data/flutter_assets")
  
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    
  file(REMOVE_RECURSE "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data/flutter_assets")
  
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Dd][Ee][Bb][Uu][Gg])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/data/flutter_assets")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Debug/data" TYPE DIRECTORY FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build//flutter_assets")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data/flutter_assets")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data" TYPE DIRECTORY FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build//flutter_assets")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data/flutter_assets")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data" TYPE DIRECTORY FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build//flutter_assets")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Runtime" OR NOT CMAKE_INSTALL_COMPONENT)
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Pp][Rr][Oo][Ff][Ii][Ll][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data/app.so")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Profile/data" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/app.so")
  elseif(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    list(APPEND CMAKE_ABSOLUTE_DESTINATION_FILES
     "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data/app.so")
    if(CMAKE_WARN_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(WARNING "ABSOLUTE path INSTALL DESTINATION : ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    if(CMAKE_ERROR_ON_ABSOLUTE_INSTALL_DESTINATION)
      message(FATAL_ERROR "ABSOLUTE path INSTALL DESTINATION forbidden (by caller): ${CMAKE_ABSOLUTE_DESTINATION_FILES}")
    endif()
    file(INSTALL DESTINATION "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/runner/Release/data" TYPE FILE FILES "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/app.so")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT)
  set(CMAKE_INSTALL_MANIFEST "install_manifest_${CMAKE_INSTALL_COMPONENT}.txt")
else()
  set(CMAKE_INSTALL_MANIFEST "install_manifest.txt")
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
file(WRITE "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/${CMAKE_INSTALL_MANIFEST}"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
