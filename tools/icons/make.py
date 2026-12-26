# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Cuts the icon sheet list.png (2048 px, transparent) into design/icons
import re, sys, pathlib
from PIL import Image
root = pathlib.Path(__file__).parents[2]
names = re.findall(r"^(\w+):\(\)=>", (root / "tools/icons/icons.js").read_text("utf8"), re.M)
leafImage_ = Image.open(sys.argv[1]).convert("RGBA")
for i, name in enumerate(names):
    x, y = i % 8 * 256, i // 8 * 256
    isLarge = leafImage_.crop((x, y, x + 256, y + 256))
    for v in (16, 22, 32, 48, 64, 96, 128, 256):
        goal = root / f"design/icons/{v}"
        goal.mkdir(parents=True, exist_ok=True)
        isLarge.resize((v, v), Image.LANCZOS).save(goal / f"{name}.png", optimize=True)
print(len(names), "ikon:", " ".join(names))
