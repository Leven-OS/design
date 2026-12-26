# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# One app: Rust core (core/), bridge (src/), UI (qml/); include leven-<name>-core/src/lib.rs.h
function(apps name module)
    # OWN_LAUNCHER: the app installs it itself, two rules for one file overwrite unreliably
    cmake_parse_arguments(A "OWN_LAUNCHER" "" "FILES;QML;LIBRARIES" ${ARGN})
    set(goal leven-${name})
    set(crate leven-${name}-core)
    # Apps without a core compute elsewhere; the calculator core belongs to platform
    set(library)
    if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/core)
        rust_core(${name} ${CMAKE_CURRENT_SOURCE_DIR}/core)
    endif()
    if(TARGET ${crate})
        set(library ${crate})
    endif()
    qt_add_executable(${goal} ${A_FILES})
    qt_add_qml_module(${goal} URI ${module} VERSION 1.0 RESOURCE_PREFIX / QML_FILES ${A_QML})
    target_include_directories(${goal} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
    target_link_libraries(${goal} PRIVATE design designplugin ${library} Qt6::Widgets Qt6::Quick Qt6::DBus ${A_LIBRARIES})
    translate(${goal} ${name})
    install(TARGETS ${goal} ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
    configure_file(${name}.desktop.in ${CMAKE_BINARY_DIR}/share/applications/${PROJECT_ID}.${name}.desktop @ONLY)
    if(NOT A_OWN_LAUNCHER)
        install(FILES ${CMAKE_BINARY_DIR}/share/applications/${PROJECT_ID}.${name}.desktop DESTINATION ${KDE_INSTALL_APPDIR})
    endif()
endfunction()
