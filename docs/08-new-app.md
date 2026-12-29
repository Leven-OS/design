# 8. New app

Each app lives in its own repository and fetches `platform` and `design`.

```
myapp/
├── CMakeLists.txt
├── cmake/parts.cmake       copy from design/cmake/parts.cmake
├── myapp.desktop.in
├── src/main.cpp
├── qml/Main.qml            start from examples/starter/Main.qml
└── translations/myapp_cs.ts
```

```cmake
cmake_minimum_required(VERSION 3.24)
project(myapp VERSION 0.1.0 LANGUAGES C CXX)
if(PROJECT_IS_TOP_LEVEL)
    set(PLATFORM_CASTI "")
    include(cmake/parts.cmake)
    parts(platform design)
    enable_testing()
endif()
# A Rust core in core/ is picked up automatically
apps(myapp MyApp FILES src/main.cpp QML qml/Main.qml)
```

```cpp
#include "launches.h"

int main(int argc, char **argv)
{
    // Name gives the app id and translation file; register C++ types in the hook
    return runApp(argc, argv, "myapp", "MyApp", [](QApplication &, QQmlApplicationEngine &) {});
}
```

`myapp.desktop.in`:

```ini
[Desktop Entry]
Type=Application
Name=My app
Name[cs]=Moje aplikace
Icon=accessories-text-editor
Exec=leven-myapp %u
Categories=Qt;Utility;
StartupNotify=true
```

The build always expects `translations/myapp_cs.ts`. Create and refresh it with Qt's `lupdate qml src -ts translations/myapp_cs.ts`, then fill in the translations.

Order of work:

1. Write down who it is for, the three main tasks and all states.
2. Sketch the three window sizes using [window anatomy](07-patterns.md).
3. Build the view from shared elements with made-up data; show it to the owner.
4. Then the core (Rust, tested) and connect it.
5. Keyboard, undo, empty and error states, translations.
6. [Review](10-review.md).

Keep the logic in the core and the look in QML: the view reports what the person did and shows what the core says.
