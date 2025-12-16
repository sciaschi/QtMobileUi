# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "MinSizeRel")
  file(REMOVE_RECURSE
  "CMakeFiles/appFoxlinShell_autogen.dir/AutogenUsed.txt"
  "CMakeFiles/appFoxlinShell_autogen.dir/ParseCache.txt"
  "appFoxlinShell_autogen"
  )
endif()
