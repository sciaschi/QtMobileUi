cmake_minimum_required(VERSION 3.16)

project(FoxlinShell VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appFoxlinShell
    main.cpp
    appmodel.cpp
    appiconprovider.cpp
)

qt_add_qml_module(appFoxlinShell
    URI FoxlinShell
    QML_FILES
        Main.qml
        QML_FILES LockScreen.qml
        QML_FILES HomeScreen.qml
        QML_FILES AppDrawer.qml
        QML_FILES AppTile.qml
    RESOURCES
        assets/wallpapers/wallpaper.jpg
        QML_FILES AppGrid.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appFoxlinShell PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appFoxlinShell
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appFoxlinShell
    PRIVATE Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS appFoxlinShell
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
