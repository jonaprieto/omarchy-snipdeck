cmake_minimum_required(VERSION 3.21)
project(snipdeck LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

find_package(Qt6 REQUIRED COMPONENTS Core Gui Network Qml Quick QuickControls2 DBus Test)

# Everything but main.cpp, shared by the app and the tests, so each source
# compiles once and a new file in src/ needs no line here.
file(GLOB snipdeck_sources CONFIGURE_DEPENDS src/*.cpp src/*.h)
list(REMOVE_ITEM snipdeck_sources ${CMAKE_SOURCE_DIR}/src/main.cpp)
add_library(snipdeck_core STATIC ${snipdeck_sources})
target_include_directories(snipdeck_core PUBLIC src)
target_link_libraries(snipdeck_core PUBLIC
  Qt6::Core Qt6::Gui Qt6::Network Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::DBus)
target_compile_options(snipdeck_core PUBLIC -Wall -Wextra)

add_executable(snipdeck src/main.cpp src/resources.qrc)
target_link_libraries(snipdeck PRIVATE snipdeck_core)

# The tests load the real Main.qml, so they carry the resources too.
enable_testing()
add_executable(snipdeck_tests tests/snipdeck_tests.cpp src/resources.qrc)
target_link_libraries(snipdeck_tests PRIVATE snipdeck_core Qt6::Test)
add_test(NAME snipdeck_tests COMMAND snipdeck_tests)
set_tests_properties(snipdeck_tests PROPERTIES ENVIRONMENT QT_QPA_PLATFORM=offscreen)

# `cmake --install build --prefix ~/.local` puts the app in the launcher
# before it is packaged; a package installs the same files under /usr.
include(GNUInstallDirs)
install(TARGETS snipdeck RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES share/snipdeck.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES share/snipdeck.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
install(FILES LICENSE DESTINATION ${CMAKE_INSTALL_DATADIR}/licenses/snipdeck)
add_test(NAME quick_capture COMMAND bash ${CMAKE_SOURCE_DIR}/tests/quick.sh $<TARGET_FILE:snipdeck>)
