# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Runnable examples of the design system: cmake -DEXAMPLES=ON
function(example name module)
    set(goal leven-example-${name})
    qt_add_executable(${goal} ${name}/main.cpp)
    qt_add_qml_module(${goal} URI ${module} VERSION 1.0 RESOURCE_PREFIX / QML_FILES ${name}/Main.qml ${ARGN})
    target_link_libraries(${goal} PRIVATE design designplugin Qt6::Widgets Qt6::Quick)
endfunction()
# Keeps Main.qml at the module root although it lives in a subfolder
foreach(f starter/Main.qml gallery/Main.qml)
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS Main.qml)
endforeach()
example(starter StarterApp)
example(gallery GalleryApp)
