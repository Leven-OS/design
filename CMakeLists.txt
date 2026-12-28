# SPDX-FileCopyrightText: 2026 Project authors
# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.24)
project(design VERSION 0.1.0 LANGUAGES C CXX)
if(PROJECT_IS_TOP_LEVEL)
    set(PLATFORM_CASTI "")
    include(cmake/parts.cmake)
    parts(platform)
    enable_testing()
endif()

# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Saved settings and colors without QML, also used by the decoration inside KWin
add_library(savedData STATIC src/settings.cpp src/settings.h src/hue.cpp src/hue.h src/bounds.h src/colors.h)
set_target_properties(savedData PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_include_directories(savedData PUBLIC src)
target_link_libraries(savedData PUBLIC Qt6::Gui)

# Shared look base: tokens, components, font, wallpapers, settings; for shell and apps
file(GLOB items RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS components/*.qml)
if(PORTABLE)
    list(REMOVE_ITEM items components/Icon.qml)
    list(APPEND items portable/Icon.qml)
    set_source_files_properties(portable/Icon.qml PROPERTIES QT_RESOURCE_ALIAS components/Icon.qml)
endif()
qt_add_library(design STATIC)
set_source_files_properties(Tokens.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(design URI Design VERSION 1.0 RESOURCE_PREFIX /
    SOURCES src/glass.cpp src/glass.h src/icons.cpp src/icons.h src/window-memory.h src/controls.h src/design.cpp src/design.h
    QML_FILES Tokens.qml ${items}
    RESOURCES components/searching.js wallpapers/mint.jpg wallpapers/blue.jpg wallpapers/purple.jpg wallpapers/raspberry.jpg wallpapers/apricot.jpg wallpapers/stone.jpg)
target_include_directories(design PUBLIC src)
target_link_libraries(design PUBLIC savedData Qt6::Gui Qt6::Qml Qt6::Quick)
if(NOT PORTABLE)
    target_link_libraries(design PUBLIC KF6::WindowSystem PRIVATE KF6::I18n)
endif()

file(GLOB fonts CONFIGURE_DEPENDS fonts/*.ttf fonts/*.txt)
file(COPY ${fonts} DESTINATION ${CMAKE_BINARY_DIR}/share/fonts/${PROJECT_ID})
install(FILES ${fonts} DESTINATION ${KDE_INSTALL_DATADIR}/fonts/${PROJECT_ID})

translate(design design)

if(PORTABLE)
    return()
endif()

# Our icon set, each image once with system names as links; gaps filled by the parent set
set(pack ${CMAKE_BINARY_DIR}/share/icons/${PROJECT_ID})
set(sizes 16 22 32 48 64 96 128 256)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS icons/names.txt)
file(STRINGS icons/names.txt icons ENCODING UTF-8)
set(partitions "")
foreach(v ${sizes})
    file(GLOB pictures CONFIGURE_DEPENDS icons/${v}/*.png)
    file(COPY ${pictures} DESTINATION ${pack}/${v})
    foreach(line ${icons})
        separate_arguments(names UNIX_COMMAND "${line}")
        list(POP_FRONT names file)
        foreach(name ${names})
            file(CREATE_LINK ${file}.png ${pack}/${v}/${name}.png SYMBOLIC)
        endforeach()
    endforeach()
    string(APPEND partitions "\n[${v}]\nSize=${v}\nType=Threshold\nThreshold=6\n")
endforeach()
list(JOIN sizes "," folders)
file(CONFIGURE OUTPUT ${pack}/index.theme CONTENT "[Icon Theme]\nName=${PROJECT_ID}\nInherits=Papirus-Dark,breeze-dark,breeze,hicolor\nDirectories=${folders}\n${partitions}" @ONLY)
install(DIRECTORY ${pack} DESTINATION ${KDE_INSTALL_ICONDIR})
