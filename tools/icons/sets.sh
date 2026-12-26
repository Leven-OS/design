#!/bin/bash
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads and builds pinned icon sets (GPL-3.0, Vince Liuice) into ~/ikony-sady/share/icons
set -e
source=$HOME/icons-source goal=$HOME/icons-sets/share/icons
mkdir -p "$source" "$goal"
# The icon cache is only for GTK and would go stale on set change
nothing=$(mktemp -d); ln -s /bin/true "$nothing/gtk-update-icon-cache"; export PATH=$nothing:$PATH DESKTOP_SESSION=
# WSL puts the computer name in NAME and Tela would use it
unset NAME
# -a for WhiteSur: own icons instead of Apple imitations
while read -r name version options; do
  ( d=$source/$name
    [ -d "$d" ] || { git init -q "$d"; git -C "$d" remote add origin "https://github.com/vinceliuice/$name-icon-theme"; }
    [ "$(git -C "$d" rev-parse HEAD 2>/dev/null)" = "$version" ] || { git -C "$d" fetch -q --depth 1 origin "$version"; git -C "$d" checkout -q "$version"; }
    bash "$d/install.sh" -d "$goal" $options >"$source/$name.log" 2>&1 || { echo "$name failed to build"; tail -5 "$source/$name.log"; }
    cp "$d"/COPYING "$goal/$name/" 2>/dev/null || cp "$d"/LICENSE "$goal/$name/" ) &
done <<'S'
WhiteSur 73d8040da51a9ed74e47c7366e7e9ff437601a5c -a
Fluent c8a244f571ef8fb47812bdc9dbce76546cedce69
Colloid ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a
Tela a1fffc5bfab716bd022dd228ee96fe3965cdb33d
S
wait
# Wrappers the system uses (names as in design/src/icons.cpp), fallback to ours and Papirus
id=org.levenos foreign=$goal/WhiteSur/apps/scalable
wrapper() { # id look base
  local k=$goal/$id-$1-$2 d f j; rm -rf "$k"; mkdir -p "$k/colored"
  for d in {places,devices,mimes,mimetypes}/scalable scalable/{places,devices,mimetypes}; do
    [ -d "$goal/$3/$d" ] || continue
    for f in "$goal/$3/$d"/*.svg; do j=${f##*/}
      case $d/$j in *places*|*mime*|*/drive-*) ln -sf "../../$3/$d/$j" "$k/colored/$j";; esac; done; done
  # Store and Photos imitate Apple brands, use a neutral image
  case $1 in whitesur|colloid)
    # A dark trash can is invisible on a dark window
    [ "$2" = light ] || for j in user-trash user-trash-full; do ln -sf "../../WhiteSur/places/scalable/$j.svg" "$k/colored/$j.svg"; done
    for j in multimedia-photo-viewer; do ln -sf ../../WhiteSur/apps/scalable/eog.svg "$k/colored/$j.svg"; done
    for j in plasmadiscover org.kde.discover; do ln -sf ../../WhiteSur/apps/scalable/org.gnome.Software.Generic.svg "$k/colored/$j.svg"; done;; esac
  # KDE menu button: the set has it only under the GTK name
  for f in "$goal/$3"/{actions,symbolic}*/{symbolic,actions,scalable}/open-menu-symbolic.svg; do
    [ -e "$f" ] && { ln -sf "../..${f#"$goal"}" "$k/colored/application-menu.svg"; break; }; done
  printf '[Icon Theme]\nName=%s\nInherits=%s,%s,Papirus-Dark,breeze-dark,breeze,hicolor\nDirectories=colored\n\n[colored]\nSize=48\nMinSize=16\nMaxSize=512\nType=Scalable\n' "$id-$1-$2" "$3" "$id" >"$k/index.theme"
}
while read -r name darkSet lightSet; do wrapper "$name" dark "$darkSet"; wrapper "$name" light "$lightSet"; done <<'S'
whitesur WhiteSur-dark WhiteSur-light
fluent Fluent-dark Fluent-light
colloid Colloid-Dark Colloid-Light
tela Tela-dark Tela-light
papirus Papirus-Dark Papirus-Light
S
rm "$nothing/gtk-update-icon-cache"; rmdir "$nothing"
ls "$goal"
