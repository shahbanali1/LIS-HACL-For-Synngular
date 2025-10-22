# Distributed under the OSI-approved BSD 3-Clause License.  See accompanying
# file Copyright.txt or https://cmake.org/licensing for details.

cmake_minimum_required(VERSION 3.5)

file(MAKE_DIRECTORY
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-src"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-build"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/tmp"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/src/pdfium-download-stamp"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/src"
  "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/src/pdfium-download-stamp"
)

set(configSubDirs Debug;Release;MinSizeRel;RelWithDebInfo)
foreach(subDir IN LISTS configSubDirs)
    file(MAKE_DIRECTORY "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/src/pdfium-download-stamp/${subDir}")
endforeach()
if(cfgdir)
  file(MAKE_DIRECTORY "E:/Flutter Projects/LIS HACL For Syngular/lis_hacl_desktop_syngular/build/windows/pdfium-download/pdfium-download-prefix/src/pdfium-download-stamp${cfgdir}") # cfgdir has leading slash
endif()
