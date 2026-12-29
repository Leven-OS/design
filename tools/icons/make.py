#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Builds Leven OS Direction B ("Architectural Tiles") PNG icons into design/icons.

Uses rsvg-convert with optical scaling (`small=True` for <= 24 px) and fonts
from design/fonts/. Optionally writes contact-sheet PNGs (--preview DIR) showing
every icon at 16, 24, 48, and 128 px on dark and light backgrounds.
"""

from __future__ import annotations
import argparse
import base64
import concurrent.futures
import os
import pathlib
import subprocess
import tempfile

from direction_b import ICONS

ROOT = pathlib.Path(__file__).resolve().parents[2]
SIZES = (16, 22, 32, 48, 64, 96, 128, 256)
PREVIEW_SIZES = (128, 48, 24, 16)


def make_fontconfig(tmp_dir: pathlib.Path) -> pathlib.Path:
    fonts_dir = ROOT / "design" / "fonts"
    conf = tmp_dir / "fonts.conf"
    conf.write_text(
        '<?xml version="1.0"?>\n'
        '<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">\n'
        "<fontconfig>\n"
        f"  <dir>{fonts_dir}</dir>\n"
        "  <dir>/usr/share/fonts</dir>\n"
        "</fontconfig>\n",
        encoding="utf-8",
    )
    return conf


def render_svg_to_png(svg: str, out_path: pathlib.Path, size: int, env: dict[str, str]) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    proc = subprocess.run(
        ["rsvg-convert", "-w", str(size), "-h", str(size), "-f", "png", "-o", str(out_path)],
        input=svg.encode("utf-8"),
        env=env,
        check=True,
    )
    _ = proc


def build_all(env: dict[str, str], workers: int = 4) -> None:
    icons_dir = ROOT / "design" / "icons"
    expected_dark = set(ICONS.keys())
    expected_light = {name for name, (_, themed) in ICONS.items() if themed}

    # Remove stale PNGs from previous icon sets
    for v in SIZES:
        d = icons_dir / str(v)
        if d.is_dir():
            for p in d.glob("*.png"):
                if p.stem not in expected_dark:
                    p.unlink()
        ld = icons_dir / "light" / str(v)
        if ld.is_dir():
            for p in ld.glob("*.png"):
                if p.stem not in expected_light:
                    p.unlink()

    jobs: list[tuple[str, pathlib.Path, int]] = []
    for name, (fn, themed) in ICONS.items():
        svg_lg_dark = fn(small=False, theme="dark")
        svg_sm_dark = fn(small=True, theme="dark")
        for v in SIZES:
            svg = svg_sm_dark if v <= 24 else svg_lg_dark
            jobs.append((svg, icons_dir / str(v) / f"{name}.png", v))
        if themed:
            svg_lg_light = fn(small=False, theme="light")
            svg_sm_light = fn(small=True, theme="light")
            for v in SIZES:
                svg = svg_sm_light if v <= 24 else svg_lg_light
                jobs.append((svg, icons_dir / "light" / str(v) / f"{name}.png", v))

    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        futs = [pool.submit(render_svg_to_png, svg, path, v, env) for svg, path, v in jobs]
        for f in concurrent.futures.as_completed(futs):
            f.result()

    print(f"Rendered {len(ICONS)} icons ({len(expected_light)} with light variants), {len(jobs)} PNG files total.")


def build_contact_sheets(preview_dir: pathlib.Path, env: dict[str, str], tmp_dir: pathlib.Path) -> None:
    preview_dir.mkdir(parents=True, exist_ok=True)
    # Render 24 px PNGs in tmp_dir so we inspect actual rasterized 16, 24, 48, 128 px
    png24: dict[tuple[str, str], bytes] = {}
    for name, (fn, themed) in ICONS.items():
        for th in ("dark", "light"):
            svg = fn(small=True, theme=th if themed else "dark")
            out = tmp_dir / f"{name}_{th}_24.png"
            render_svg_to_png(svg, out, 24, env)
            png24[(name, th)] = out.read_bytes()

    icons_dir = ROOT / "design" / "icons"
    names = list(ICONS.keys())
    cols = 8
    card_w = 186
    card_h = 280
    gap = 14
    pad = 28
    header_h = 64

    # Split into 2 sheets of <= 32 icons each so every icon is large & crystal clear
    chunk_size = 32
    chunks = [names[i : i + chunk_size] for i in range(0, len(names), chunk_size)]

    for th in ("dark", "light"):
        bg = "#161a19" if th == "dark" else "#fafbfb"
        card_bg = "#1e2322" if th == "dark" else "#f0f3f2"
        card_stroke = "#2c3432" if th == "dark" else "#dce2e0"
        fg = "#eef4f1" if th == "dark" else "#161d1a"
        sub = "#93a39d" if th == "dark" else "#5c6b65"

        for ci, chunk in enumerate(chunks, start=1):
            rows = (len(chunk) + cols - 1) // cols
            w = pad * 2 + cols * card_w + (cols - 1) * gap
            h = pad * 2 + header_h + rows * card_h + (rows - 1) * gap

            parts = [
                f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
                f'<rect width="{w}" height="{h}" fill="{bg}"/>',
                f'<text x="{pad}" y="{pad + 28}" font-family="Sora, sans-serif" font-size="24" font-weight="600" fill="{fg}">'
                f'Leven OS Direction B — Contact Sheet {ci}/{len(chunks)} ({th.title()})</text>',
                f'<text x="{pad}" y="{pad + 48}" font-family="Sora, sans-serif" font-size="13" fill="{sub}">'
                f'Actual rendered PNGs at 128, 48, 24 and 16 px on {bg}</text>',
            ]

            for idx, name in enumerate(chunk):
                r, c = divmod(idx, cols)
                cx = pad + c * (card_w + gap)
                cy = pad + header_h + r * (card_h + gap)
                _, themed = ICONS[name]
                parts.append(
                    f'<rect x="{cx}" y="{cy}" width="{card_w}" height="{card_h}" rx="12" '
                    f'fill="{card_bg}" stroke="{card_stroke}" stroke-width="1"/>'
                )
                parts.append(
                    f'<text x="{cx + card_w / 2}" y="{cy + 24}" text-anchor="middle" '
                    f'font-family="Sora, sans-serif" font-size="12" font-weight="600" fill="{fg}">{name}</text>'
                )

                def get_b64(sz: int) -> str:
                    if sz == 24:
                        raw = png24[(name, th)]
                    elif themed and th == "light":
                        raw = (icons_dir / "light" / str(sz) / f"{name}.png").read_bytes()
                    else:
                        raw = (icons_dir / str(sz) / f"{name}.png").read_bytes()
                    return "data:image/png;base64," + base64.b64encode(raw).decode("ascii")

                # 128 px
                parts.append(f'<image x="{cx + (card_w - 128) / 2}" y="{cy + 36}" width="128" height="128" href="{get_b64(128)}"/>')
                # 48 px
                parts.append(f'<image x="{cx + (card_w - 48) / 2}" y="{cy + 174}" width="48" height="48" href="{get_b64(48)}"/>')
                # 24 px & 16 px side by side
                parts.append(f'<image x="{cx + 56}" y="{cy + 236}" width="24" height="24" href="{get_b64(24)}"/>')
                parts.append(f'<image x="{cx + 106}" y="{cy + 240}" width="16" height="16" href="{get_b64(16)}"/>')
                parts.append(
                    f'<text x="{cx + 68}" y="{cy + 272}" text-anchor="middle" font-family="Sora, sans-serif" font-size="10" fill="{sub}">24</text>'
                    f'<text x="{cx + 114}" y="{cy + 272}" text-anchor="middle" font-family="Sora, sans-serif" font-size="10" fill="{sub}">16</text>'
                )

            parts.append("</svg>")
            svg_text = "".join(parts)
            out_png = preview_dir / f"sheet-{ci}-{th}.png"
            subprocess.run(
                ["rsvg-convert", "-f", "png", "-o", str(out_png)],
                input=svg_text.encode("utf-8"),
                env=env,
                check=True,
            )
            print(f"Wrote {out_png}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Build Leven OS Direction B icon set.")
    parser.add_argument("--preview", type=pathlib.Path, help="Also write contact sheets to this directory")
    parser.add_argument("--workers", type=int, default=4, help="Parallel rsvg-convert workers")
    args = parser.parse_args()

    with tempfile.TemporaryDirectory() as td:
        tmp = pathlib.Path(td)
        conf = make_fontconfig(tmp)
        env = os.environ.copy()
        env["FONTCONFIG_FILE"] = str(conf)
        build_all(env, workers=args.workers)
        if args.preview:
            build_contact_sheets(args.preview, env, tmp)


if __name__ == "__main__":
    main()
