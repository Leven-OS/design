#!/bin/bash
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds one app as a .flatpak file: flatpak.sh <app repository> <folder with platform and design> <folder>
# The app lists what it may reach in packaging/flatpak-permissions, one finish-arg per line.
# Needs flatpak-builder and, from Flathub, org.kde.Sdk//6.11 with org.freedesktop.Sdk.Extension.rust-stable
set -euo pipefail
app=$(realpath "$1") parts=$(realpath "$2") B=$(realpath -m "$3")
name=$(sed -n 's/^apps(\([a-z]*\) .*/\1/p' "$app/CMakeLists.txt")
id=org.levenos.$name S=$B/sources
rm -rf "$S"; mkdir -p "$S"
for c in platform design; do rsync -a --exclude=/.git --exclude=/build "$parts/$c/" "$S/$c/"; done
rsync -a --exclude=/.git --exclude=/build "$app/" "$S/app/"
# The picture of the app comes from our icon set under the name the launcher asks for
theme=$(sed -n 's/^Icon=//p' "$S/app/$name.desktop.in")
picture=$(awk -v n="$theme" '{for (i = 2; i <= NF; i++) if ($i == n) {print $1; exit}}' "$S/design/icons/names.txt")
[ -n "$picture" ] || { echo "No picture for $theme in design" >&2; exit 1; }
for size in 48 64 128 256; do cp "$S/design/icons/$size/$picture.png" "$S/icon-$size.png"; done
{
    cat <<Y
id: $id
runtime: org.kde.Platform
runtime-version: '6.11'
sdk: org.kde.Sdk
sdk-extensions: [org.freedesktop.Sdk.Extension.rust-stable]
command: leven-$name
finish-args:
  - --socket=wayland
  - --socket=fallback-x11
  - --share=ipc
  - --device=dri
Y
    sed -n 's/^--/  - --/p' "$app/packaging/flatpak-permissions"
    cat <<Y
cleanup: [/include, /lib/cmake, '*.a']
build-options:
  append-path: /usr/lib/sdk/rust-stable/bin
  # Rust libraries are downloaded during the build
  build-args: [--share=network]
modules:
Y
    [ ! -f "$app/packaging/flatpak-modules.yml" ] || cat "$app/packaging/flatpak-modules.yml"
    cat <<Y
  # Fonts and our icons
  - name: design
    buildsystem: cmake-ninja
    config-opts: [-DCMAKE_BUILD_TYPE=Release, -DPARTS=/run/build/design/parts]
    sources:
      - {type: dir, path: sources/design}
      - {type: dir, path: sources/platform, dest: parts/platform}
  - name: $name
    buildsystem: cmake-ninja
    # Inside the module folder, the only one kept: generated headers link into it
    build-options:
      env:
        CARGO_HOME: /run/build/$name/cargo
    config-opts: [-DCMAKE_BUILD_TYPE=Release, -DPARTS=/run/build/$name/parts]
    post-install:
      - sed -i 's/^Icon=.*/Icon=$id/' /app/share/applications/$id.desktop
      - for s in 48 64 128 256; do install -D -m644 icon-\$s.png /app/share/icons/hicolor/\${s}x\$s/apps/$id.png; done
    sources:
      - {type: dir, path: sources/app}
      - {type: dir, path: sources/platform, dest: parts/platform}
      - {type: dir, path: sources/design, dest: parts/design}
Y
    for size in 48 64 128 256; do echo "      - {type: file, path: sources/icon-$size.png}"; done
} >"$B/$id.yml"
cd "$B"; flatpak-builder --user --force-clean --disable-rofiles-fuse --repo=repo --state-dir=state build "$id.yml"
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo repo "leven-$name.flatpak" "$id"
ls -la "leven-$name.flatpak"
