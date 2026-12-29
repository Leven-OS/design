# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later AND CC-BY-SA-4.0
"""Direction B ("Architectural Tiles") full icon set generator for Leven OS.

Unified matte-anodized tiles (rx=24 on 128 grid) for applications, paired with
free-form architectural silhouettes for folders, files, trash, and monochrome
status glyphs. Every icon supports optical scaling (`small=True` for <= 24 px)
and theme adaptation (`theme="dark"` or `"light"`) for monochrome/status icons.
"""

from __future__ import annotations
import math
from typing import Callable

_uid_counter = 0


def _uid(prefix: str) -> str:
    global _uid_counter
    _uid_counter += 1
    return f"db_{prefix}_{_uid_counter}"


def _tile(top_col: str, bot_col: str, bevel_col: str, body: str, extra_defs: str = "") -> str:
    gid = _uid("t")
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128" fill="none">'
        "<defs>"
        f'<linearGradient id="{gid}bg" x1="64" y1="8" x2="64" y2="120" gradientUnits="userSpaceOnUse">'
        f'<stop offset="0" stop-color="{top_col}"/><stop offset="1" stop-color="{bot_col}"/>'
        "</linearGradient>"
        f'<clipPath id="{gid}cp"><rect x="8" y="8" width="112" height="112" rx="24"/></clipPath>'
        f"{extra_defs}"
        "</defs>"
        f'<rect x="8" y="10" width="112" height="112" rx="24" fill="{bevel_col}"/>'
        f'<rect x="8" y="8" width="112" height="112" rx="24" fill="url(#{gid}bg)"/>'
        f'<g clip-path="url(#{gid}cp)">{body}</g>'
        '<rect x="8.75" y="8.75" width="110.5" height="110.5" rx="23.25" '
        'stroke="#ffffff" stroke-opacity="0.16" stroke-width="1.5"/>'
        "</svg>"
    )


def _free(body: str, defs: str = "") -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128" fill="none">'
        + (f"<defs>{defs}</defs>" if defs else "")
        + body
        + "</svg>"
    )


def _lobe_gear(cx: float, cy: float, r_outer: float, r_inner: float, teeth: int, top_deg: float, base_deg: float) -> str:
    step = 360.0 / teeth

    def pt(r: float, deg: float) -> tuple[float, float]:
        rad = math.radians(deg - 90.0)
        return (round(cx + r * math.cos(rad), 2), round(cy + r * math.sin(rad), 2))

    parts: list[str] = []
    for i in range(teeth):
        mid = i * step
        p1 = pt(r_inner, mid - base_deg / 2)
        p2 = pt(r_outer, mid - top_deg / 2)
        p3 = pt(r_outer, mid + top_deg / 2)
        p4 = pt(r_inner, mid + base_deg / 2)
        p5 = pt(r_inner, (i + 1) * step - base_deg / 2)
        parts.append(f"{'M' if i == 0 else 'L'}{p1[0]} {p1[1]}")
        parts.append(f"L{p2[0]} {p2[1]}A{r_outer} {r_outer} 0 0 1 {p3[0]} {p3[1]}L{p4[0]} {p4[1]}")
        parts.append(f"A{r_inner} {r_inner} 0 0 1 {p5[0]} {p5[1]}")
    return "".join(parts) + "Z"


def _folder_base(emblem: str = "", small: bool = False) -> str:
    gid = _uid("fld")
    defs = (
        f'<linearGradient id="{gid}b" x1="12" y1="22" x2="116" y2="96" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#c99b49"/><stop offset="1" stop-color="#a1772f"/>'
        "</linearGradient>"
        f'<linearGradient id="{gid}f" x1="12" y1="40" x2="116" y2="114" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#f2cd7c"/><stop offset="1" stop-color="#d4a246"/>'
        "</linearGradient>"
    )
    ridge = (
        ""
        if small
        else '<path d="M62 31h46" stroke="#fff7e3" stroke-opacity="0.55" stroke-width="1.6" stroke-linecap="round"/>'
    )
    return _free(
        f'<path d="M14 32a10 10 0 0 1 10-10h25l9 10h46a10 10 0 0 1 10 10v56a10 10 0 0 1-10 10H24a10 10 0 0 1-10-10V32z" fill="url(#{gid}b)"/>'
        '<path d="M12 46a8 8 0 0 1 8-8h34l8-6h46a8 8 0 0 1 8 8v60a10 10 0 0 1-10 10H22a10 10 0 0 1-10-10V46z" fill="#946a25"/>'
        f'<path d="M12 44a8 8 0 0 1 8-8h34l8-6h46a8 8 0 0 1 8 8v59a10 10 0 0 1-10 10H22a10 10 0 0 1-10-10V44z" fill="url(#{gid}f)"/>'
        f"{ridge}{emblem}",
        defs,
    )


def _doc_sheet(accent: str, accent_dark: str, body: str, small: bool = False) -> str:
    gid = _uid("doc")
    defs = (
        f'<linearGradient id="{gid}p" x1="22" y1="12" x2="106" y2="116" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#fbfdfd"/><stop offset="1" stop-color="#e3eceb"/>'
        "</linearGradient>"
        f'<clipPath id="{gid}cp">'
        '<path d="M22 22a10 10 0 0 1 10-10h46l28 28v66a10 10 0 0 1-10 10H32a10 10 0 0 1-10-10V22z"/>'
        "</clipPath>"
    )
    stroke_w = 2.6 if small else 1.8
    return _free(
        '<path d="M22 24a10 10 0 0 1 10-10h46l28 28v66a10 10 0 0 1-10 10H32a10 10 0 0 1-10-10V24z" fill="#9fb0ad"/>'
        f'<path d="M22 22a10 10 0 0 1 10-10h46l28 28v66a10 10 0 0 1-10 10H32a10 10 0 0 1-10-10V22z" fill="url(#{gid}p)"/>'
        f'<g clip-path="url(#{gid}cp)">'
        f'<rect x="22" y="12" width="10" height="104" fill="{accent}"/>'
        f"{body}"
        "</g>"
        f'<path d="M78 12v20a8 8 0 0 0 8 8h20z" fill="{accent_dark}" fill-opacity="0.22"/>'
        '<path d="M78 12v18a10 10 0 0 0 10 10h18z" fill="#cdd9d7"/>'
        f'<path d="M22 22a10 10 0 0 1 10-10h46l28 28v66a10 10 0 0 1-10 10H32a10 10 0 0 1-10-10V22z" '
        f'stroke="#6e807e" stroke-opacity="0.4" stroke-width="{stroke_w}"/>',
        defs,
    )


def _ink(theme: str) -> str:
    return "#eef4f1" if theme == "dark" else "#1c2623"


def _muted(theme: str) -> tuple[str, str]:
    return ("#eef4f1", "0.24") if theme == "dark" else ("#1c2623", "0.22")


# ---------------------------------------------------------------------------
# 1. APPLICATIONS (Unified architectural matte tiles)
# ---------------------------------------------------------------------------

def icon_settings(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("set")
    gear = _lobe_gear(64, 64, 41, 31, 6, 17, 27)
    defs = (
        f'<linearGradient id="{gid}g" x1="34" y1="24" x2="94" y2="104" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#f2f6f8"/><stop offset="1" stop-color="#b4c2cb"/>'
        "</linearGradient>"
    )
    return _tile(
        "#38434a", "#222a2f", "#151b1e",
        f'<circle cx="64" cy="64" r="46" fill="#000000" fill-opacity="0.18"/>'
        f'<path d="{gear}" fill="url(#{gid}g)"/>'
        f'<circle cx="64" cy="64" r="{18 if small else 19}" fill="#283238"/>'
        f'<circle cx="64" cy="64" r="{9.5 if small else 10}" fill="#2bc47e"/>',
        defs,
    )


def icon_files(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("fil")
    defs = (
        f'<linearGradient id="{gid}f" x1="28" y1="48" x2="100" y2="98" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#ffd470"/><stop offset="1" stop-color="#e8a229"/>'
        "</linearGradient>"
    )
    bar = "" if small else '<rect x="48" y="67" width="32" height="6" rx="3" fill="#ffffff" fill-opacity="0.65"/>'
    return _tile(
        "#345f8f", "#1f3f66", "#152c47",
        '<path d="M28 42a8 8 0 0 1 8-8h19l7 7h30a8 8 0 0 1 8 8v38a9 9 0 0 1-9 9H37a9 9 0 0 1-9-9V42z" fill="#e9f1f7" fill-opacity="0.92"/>'
        f'<path d="M26 53a8 8 0 0 1 8-8h60a8 8 0 0 1 8 8v34a9 9 0 0 1-9 9H35a9 9 0 0 1-9-9V53z" fill="url(#{gid}f)"/>'
        f"{bar}",
        defs,
    )


def icon_store(small: bool = False, theme: str = "dark") -> str:
    sw = 8.5 if small else 7
    return _tile(
        "#1f8f60", "#115d3e", "#0a3f29",
        f'<path d="M47 48V38c0-9.5 7.6-16 17-16s17 6.5 17 16v10" stroke="#9cf5c4" stroke-width="{sw}" stroke-linecap="round"/>'
        '<path d="M31 48a6 6 0 0 1 6-6h54a6 6 0 0 1 6 6l4 44a10 10 0 0 1-10 11H37a10 10 0 0 1-10-11l4-44z" fill="#f5faf7"/>'
        f'<path d="M64 58v24M52 72l12 12 12-12" stroke="#14754d" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>',
    )


def icon_calculator(small: bool = False, theme: str = "dark") -> str:
    sw = 8 if small else 6.5
    div = 4 if small else 3
    return _tile(
        "#3c454c", "#252c31", "#181d20",
        '<rect x="64" y="64" width="56" height="56" fill="#e06d38"/>'
        f'<path d="M64 8v112M8 64h112" stroke="#1b2125" stroke-width="{div}"/>'
        f'<path d="M37 26v22M26 37h22" stroke="#eef3f5" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<path d="M80 37h22" stroke="#eef3f5" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<path d="M29 83l16 16M45 83L29 99" stroke="#eef3f5" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<path d="M80 86h22M80 98h22" stroke="#ffffff" stroke-width="{sw}" stroke-linecap="round"/>',
    )


def icon_calendar(small: bool = False, theme: str = "dark") -> str:
    r = 5 if small else 4.2
    y = 100 if small else 97
    fw = 600 if small else 500
    fs = 52 if small else 48
    return _tile(
        "#fcfdfd", "#e6eceb", "#bcc6c5",
        '<rect x="8" y="8" width="112" height="36" fill="#2968a8"/>'
        f'<circle cx="36" cy="26" r="{r}" fill="#e6f1fc"/>'
        f'<circle cx="92" cy="26" r="{r}" fill="#e6f1fc"/>'
        f'<text x="64" y="{y}" text-anchor="middle" font-family="Sora, sans-serif" '
        f'font-weight="{fw}" font-size="{fs}" letter-spacing="-1.5" fill="#1d272c">28</text>',
    )


def icon_notes(small: bool = False, theme: str = "dark") -> str:
    lines = (
        '<rect x="28" y="54" width="54" height="8" rx="4" fill="#3a4c56"/>'
        '<rect x="28" y="74" width="72" height="8" rx="4" fill="#637884"/>'
        '<rect x="28" y="94" width="44" height="8" rx="4" fill="#23a566"/>'
        if small
        else '<rect x="28" y="52" width="58" height="6.5" rx="3.25" fill="#32434d"/>'
        '<rect x="28" y="68" width="72" height="6.5" rx="3.25" fill="#607582"/>'
        '<rect x="28" y="84" width="66" height="6.5" rx="3.25" fill="#607582"/>'
        '<rect x="28" y="100" width="42" height="6.5" rx="3.25" fill="#23a566"/>'
    )
    return _tile(
        "#fcfdfd", "#e7eeed", "#bcc7c6",
        '<rect x="8" y="8" width="112" height="28" fill="#2c6f64"/>'
        f"{lines}",
    )


def icon_pdf(small: bool = False, theme: str = "dark") -> str:
    # Crimson architectural tile + crisp folded document with red seal ribbon
    lines = (
        '<rect x="42" y="66" width="44" height="8" rx="4" fill="#c93b3b"/>'
        '<rect x="42" y="82" width="30" height="8" rx="4" fill="#d97b7b"/>'
        if small
        else '<rect x="42" y="64" width="44" height="6.5" rx="3.25" fill="#c93b3b"/>'
        '<rect x="42" y="77" width="44" height="6" rx="3" fill="#d68585"/>'
        '<rect x="42" y="89" width="28" height="6" rx="3" fill="#d68585"/>'
    )
    return _tile(
        "#c93f3b", "#8f2321", "#611514",
        '<path d="M32 30a8 8 0 0 1 8-8h32l24 24v52a8 8 0 0 1-8 8H40a8 8 0 0 1-8-8V30z" fill="#fbf7f7"/>'
        '<path d="M72 22v16a8 8 0 0 0 8 8h16z" fill="#e8b8b7"/>'
        f"{lines}",
    )


def icon_photos(small: bool = False, theme: str = "dark") -> str:
    sun_r = 12 if small else 11
    return _tile(
        "#25737d", "#154954", "#0d3038",
        '<rect x="22" y="26" width="84" height="76" rx="12" fill="#edf6f7"/>'
        '<clipPath id="ph_c"><rect x="28" y="32" width="72" height="64" rx="7"/></clipPath>'
        '<g clip-path="url(#ph_c)">'
        '<rect x="28" y="32" width="72" height="64" fill="#3da3ad"/>'
        f'<circle cx="79" cy="49" r="{sun_r}" fill="#ffd269"/>'
        '<path d="M24 96l26-34 22 24 14-14 20 24z" fill="#185a63"/>'
        '<path d="M24 96l26-34 15 16-17 18z" fill="#21727d"/>'
        "</g>",
    )


def icon_player(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("ply")
    defs = (
        f'<linearGradient id="{gid}p" x1="46" y1="36" x2="92" y2="92" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#d8dcf7"/>'
        "</linearGradient>"
    )
    bar = "" if small else '<rect x="30" y="96" width="68" height="6" rx="3" fill="#ffffff" fill-opacity="0.28"/><rect x="30" y="96" width="32" height="6" rx="3" fill="#7be3b3"/>'
    return _tile(
        "#5b4899", "#37286b", "#24194a",
        f'<path d="M48 36c0-4.2 4.6-6.8 8.2-4.6l36 22c3.5 2.1 3.5 7.1 0 9.2l-36 22c-3.6 2.2-8.2-.4-8.2-4.6V36z" fill="url(#{gid}p)"/>'
        f"{bar}",
        defs,
    )


def icon_screenshot(small: bool = False, theme: str = "dark") -> str:
    sw = 8 if small else 6.5
    return _tile(
        "#2f6f85", "#1c4a5c", "#11303d",
        f'<path d="M28 46V34a6 6 0 0 1 6-6h12M82 28h12a6 6 0 0 1 6 6v12M100 82v12a6 6 0 0 1-6 6H82M46 100H34a6 6 0 0 1-6-6V82" '
        f'stroke="#e6f5fa" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
        f'<circle cx="64" cy="64" r="{20 if small else 21}" fill="#e6f5fa"/>'
        f'<circle cx="64" cy="64" r="{10 if small else 11}" fill="#1c4a5c"/>'
        f'<circle cx="64" cy="64" r="{4.5 if small else 5}" fill="#2bc47e"/>',
    )


def icon_performance(small: bool = False, theme: str = "dark") -> str:
    sw = 8.5 if small else 7
    grid = (
        ""
        if small
        else '<path d="M22 44h84M22 64h84M22 84h84" stroke="#ffffff" stroke-opacity="0.10" stroke-width="2"/>'
    )
    return _tile(
        "#2e3940", "#1b2328", "#11161a",
        f"{grid}"
        '<path d="M20 72h18l11-28 15 44 13-28 10 12h21" '
        f'stroke="#2bc47e" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
        f'<circle cx="104" cy="72" r="{6 if small else 5.5}" fill="#9cf5c4"/>',
    )


def icon_clock(small: bool = False, theme: str = "dark") -> str:
    sw = 7.5 if small else 6
    ticks = (
        ""
        if small
        else '<path d="M64 28v6M64 94v6M28 64h6M94 64h6" stroke="#8a9aa6" stroke-width="3.5" stroke-linecap="round"/>'
    )
    return _tile(
        "#324252", "#1e2936", "#131b24",
        '<circle cx="64" cy="64" r="42" fill="#f3f7f9"/>'
        f"{ticks}"
        f'<path d="M64 64V41" stroke="#1e2936" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<path d="M64 64l19 11" stroke="#e06d38" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<circle cx="64" cy="64" r="{5.5 if small else 5}" fill="#1e2936"/>',
    )


def icon_installer(small: bool = False, theme: str = "dark") -> str:
    sw = 8.5 if small else 7
    return _tile(
        "#207a5a", "#124f3a", "#0b3627",
        '<rect x="26" y="76" width="76" height="24" rx="8" fill="#e9f5f0"/>'
        '<circle cx="88" cy="88" r="4.5" fill="#207a5a"/>'
        f'<path d="M64 28v36M48 50l16 16 16-16" stroke="#ffffff" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>',
    )


def icon_downloads(small: bool = False, theme: str = "dark") -> str:
    sw = 8.5 if small else 7
    return _tile(
        "#2a6ea6", "#1a4a75", "#113252",
        f'<path d="M64 26v44M46 54l18 18 18-18" stroke="#ffffff" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="M30 88h68" stroke="#9ad4ff" stroke-width="{sw + 1}" stroke-linecap="round"/>',
    )


def icon_web(small: bool = False, theme: str = "dark") -> str:
    return _tile(
        "#2978b5", "#174d7a", "#0e3354",
        '<circle cx="64" cy="64" r="41" fill="#edf6fc"/>'
        '<circle cx="64" cy="64" r="33" fill="#236da6"/>'
        '<path d="M84 44L71 71 44 84 57 57z" fill="#e06d38"/>'
        '<path d="M64 64l7 7-27 13 13-27z" fill="#f3f8fc"/>'
        '<circle cx="64" cy="64" r="5" fill="#174d7a"/>',
    )


def icon_mail(small: bool = False, theme: str = "dark") -> str:
    sw = 6.5 if small else 5.5
    return _tile(
        "#3268a8", "#1e4475", "#132d52",
        '<rect x="22" y="34" width="84" height="60" rx="10" fill="#f4f8fc"/>'
        f'<path d="M26 40l38 29 38-29" stroke="#285894" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>',
    )


def icon_music(small: bool = False, theme: str = "dark") -> str:
    return _tile(
        "#b53d6c", "#7a2146", "#54132e",
        '<path d="M51 82V42l40-10v40" stroke="#fff2f7" stroke-width="8.5" stroke-linecap="round" stroke-linejoin="round"/>'
        '<path d="M51 54l40-10" stroke="#ffb8d2" stroke-width="7" stroke-linecap="round"/>'
        '<circle cx="43" cy="84" r="12" fill="#fff2f7"/>'
        '<circle cx="83" cy="74" r="12" fill="#fff2f7"/>',
    )


def icon_terminal(small: bool = False, theme: str = "dark") -> str:
    sw = 9 if small else 7.5
    return _tile(
        "#2d353b", "#1a2024", "#101417",
        f'<path d="M32 46l22 18-22 18" stroke="#2bc47e" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="M62 82h32" stroke="#eef4f1" stroke-width="{sw}" stroke-linecap="round"/>',
    )


def icon_archive(small: bool = False, theme: str = "dark") -> str:
    teeth = (
        '<rect x="59" y="24" width="10" height="10" rx="2" fill="#fff5e0"/>'
        '<rect x="59" y="42" width="10" height="10" rx="2" fill="#fff5e0"/>'
        if small
        else '<rect x="58" y="22" width="8" height="7" rx="1.5" fill="#fff5e0"/>'
        '<rect x="64" y="32" width="8" height="7" rx="1.5" fill="#fff5e0"/>'
        '<rect x="58" y="42" width="8" height="7" rx="1.5" fill="#fff5e0"/>'
        '<rect x="64" y="52" width="8" height="7" rx="1.5" fill="#fff5e0"/>'
    )
    return _tile(
        "#9e6d3b", "#6e4721", "#4a2e13",
        '<rect x="54" y="8" width="20" height="62" fill="#4a2e13" fill-opacity="0.35"/>'
        f"{teeth}"
        '<rect x="50" y="66" width="28" height="32" rx="8" fill="#f7efe2"/>'
        '<rect x="58" y="78" width="12" height="10" rx="3" fill="#825529"/>',
    )


def icon_painting(small: bool = False, theme: str = "dark") -> str:
    return _tile(
        "#7d4a8c", "#512b5e", "#361a40",
        '<path d="M64 26c-22 0-38 16-38 37 0 18 13 33 32 33 6 0 10-3 10-8 0-3-2-6-2-9 0-4 3-7 8-7h8c11 0 20-8 20-19 0-15-16-27-38-27z" fill="#f7f2fa"/>'
        '<circle cx="46" cy="54" r="6.5" fill="#e06d38"/>'
        '<circle cx="62" cy="43" r="6.5" fill="#f0b63a"/>'
        '<circle cx="80" cy="49" r="6.5" fill="#2bc47e"/>'
        '<circle cx="46" cy="73" r="6.5" fill="#3a84c9"/>',
    )


# ---------------------------------------------------------------------------
# 2. FOLDERS & PLACES (Free-form architectural sand-gold folders)
# ---------------------------------------------------------------------------

def icon_folder(small: bool = False, theme: str = "dark") -> str:
    return _folder_base("", small)


def icon_folder_home(small: bool = False, theme: str = "dark") -> str:
    emb = (
        '<path d="M64 56L42 74h7v18h30V74h7L64 56z" fill="#7d5516"/>'
        if small
        else '<path d="M64 55L42 74h7v19h10V80h10v13h10V74h7L64 55z" fill="#855b18"/>'
    )
    return _folder_base(emb, small)


def icon_folder_desktop(small: bool = False, theme: str = "dark") -> str:
    emb = (
        '<rect x="40" y="57" width="48" height="30" rx="5" fill="#7d5516"/>'
        '<rect x="52" y="91" width="24" height="5" rx="2.5" fill="#7d5516"/>'
        if small
        else '<rect x="40" y="56" width="48" height="30" rx="5" stroke="#855b18" stroke-width="5.5"/>'
        '<path d="M52 93h24M64 86v7" stroke="#855b18" stroke-width="5.5" stroke-linecap="round"/>'
    )
    return _folder_base(emb, small)


def icon_folder_documents(small: bool = False, theme: str = "dark") -> str:
    emb = (
        '<path d="M46 56h24l12 12v25a4 4 0 0 1-4 4H46a4 4 0 0 1-4-4V60a4 4 0 0 1 4-4z" fill="#7d5516"/>'
        if small
        else '<path d="M46 55h22l14 14v24a4 4 0 0 1-4 4H46a4 4 0 0 1-4-4V59a4 4 0 0 1 4-4z" stroke="#855b18" stroke-width="5" stroke-linejoin="round"/>'
        '<path d="M52 74h20M52 84h14" stroke="#855b18" stroke-width="5" stroke-linecap="round"/>'
    )
    return _folder_base(emb, small)


def icon_folder_download(small: bool = False, theme: str = "dark") -> str:
    sw = 7.5 if small else 6
    emb = (
        f'<path d="M64 55v28M50 71l14 14 14-14M44 93h40" stroke="#7d5516" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
    )
    return _folder_base(emb, small)


def icon_folder_music(small: bool = False, theme: str = "dark") -> str:
    emb = (
        '<path d="M56 85V60l24-5v24" stroke="#7d5516" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>'
        '<circle cx="51" cy="86" r="7.5" fill="#7d5516"/>'
        '<circle cx="75" cy="80" r="7.5" fill="#7d5516"/>'
    )
    return _folder_base(emb, small)


def icon_folder_pictures(small: bool = False, theme: str = "dark") -> str:
    emb = (
        '<rect x="40" y="56" width="48" height="36" rx="6" stroke="#7d5516" stroke-width="5.5"/>'
        '<path d="M44 88l13-15 11 11 7-7 10 11z" fill="#7d5516"/>'
        '<circle cx="75" cy="67" r="4.5" fill="#7d5516"/>'
    )
    return _folder_base(emb, small)


def icon_folder_videos(small: bool = False, theme: str = "dark") -> str:
    emb = '<path d="M53 58c0-3 3.3-4.8 5.9-3.2l24 15c2.4 1.5 2.4 5 0 6.5l-24 15c-2.6 1.6-5.9-.3-5.9-3.2V58z" fill="#7d5516"/>'
    return _folder_base(emb, small)


def icon_folder_network(small: bool = False, theme: str = "dark") -> str:
    sw = 5.5 if small else 4.8
    emb = (
        f'<circle cx="64" cy="74" r="19" stroke="#7d5516" stroke-width="{sw}"/>'
        f'<path d="M45 74h38M64 55c6 5 9 11.5 9 19s-3 14-9 19c-6-5-9-11.5-9-19s3-14 9-19z" stroke="#7d5516" stroke-width="{sw - 0.8}"/>'
    )
    return _folder_base(emb, small)


# ---------------------------------------------------------------------------
# 3. TRASH (Free-form architectural cylindrical bin)
# ---------------------------------------------------------------------------

def icon_user_trash(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("trs")
    defs = (
        f'<linearGradient id="{gid}b" x1="30" y1="36" x2="98" y2="116" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#cdd8de"/><stop offset="1" stop-color="#8797a1"/>'
        "</linearGradient>"
    )
    ribs = (
        '<path d="M52 60v36M76 60v36" stroke="#3f4e57" stroke-width="7.5" stroke-linecap="round"/>'
        if small
        else '<path d="M48 58v40M64 58v40M80 58v40" stroke="#42515a" stroke-opacity="0.65" stroke-width="6" stroke-linecap="round"/>'
    )
    return _free(
        '<rect x="46" y="13" width="36" height="9" rx="4.5" fill="#7c8d97"/>'
        '<rect x="20" y="24" width="88" height="10" rx="5" fill="#b7c6ce"/>'
        '<rect x="28" y="40" width="72" height="78" rx="12" fill="#5b6a73"/>'
        f'<rect x="28" y="38" width="72" height="77" rx="12" fill="url(#{gid}b)"/>'
        '<rect x="28" y="38" width="72" height="11" rx="4" fill="#6d7e88" fill-opacity="0.35"/>'
        f"{ribs}",
        defs,
    )


def icon_user_trash_full(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("trf")
    defs = (
        f'<linearGradient id="{gid}b" x1="30" y1="42" x2="98" y2="116" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#cdd8de"/><stop offset="1" stop-color="#8797a1"/>'
        "</linearGradient>"
    )
    ribs = (
        '<path d="M52 64v34M76 64v34" stroke="#3f4e57" stroke-width="7.5" stroke-linecap="round"/>'
        if small
        else '<path d="M48 62v38M64 62v38M80 62v38" stroke="#42515a" stroke-opacity="0.65" stroke-width="6" stroke-linecap="round"/>'
    )
    return _free(
        # Crumpled paper sheets peeking out (tinted so visible on both light & dark)
        '<path d="M38 44l10-16 20 8-4 14z" fill="#dbe6ec" stroke="#899ca6" stroke-width="1.5"/>'
        '<path d="M62 46l12-18 18 12-8 12z" fill="#f2cd7c" stroke="#b58732" stroke-width="1.5"/>'
        # Tilted lid
        '<g transform="rotate(-10 64 26)">'
        '<rect x="46" y="10" width="36" height="9" rx="4.5" fill="#7c8d97"/>'
        '<rect x="20" y="21" width="88" height="10" rx="5" fill="#b7c6ce"/>'
        "</g>"
        # Bin body
        '<rect x="28" y="44" width="72" height="74" rx="12" fill="#5b6a73"/>'
        f'<rect x="28" y="42" width="72" height="73" rx="12" fill="url(#{gid}b)"/>'
        '<rect x="28" y="42" width="72" height="11" rx="4" fill="#6d7e88" fill-opacity="0.35"/>'
        f"{ribs}",
        defs,
    )


# ---------------------------------------------------------------------------
# 4. FILE / MIME TYPES (Free-form folded architectural sheets)
# ---------------------------------------------------------------------------

def icon_file(small: bool = False, theme: str = "dark") -> str:
    return _doc_sheet("#7e919c", "#52636d", "", small)


def icon_file_text(small: bool = False, theme: str = "dark") -> str:
    lines = (
        '<rect x="42" y="54" width="46" height="8" rx="4" fill="#465963"/>'
        '<rect x="42" y="72" width="46" height="8" rx="4" fill="#748894"/>'
        '<rect x="42" y="90" width="32" height="8" rx="4" fill="#748894"/>'
        if small
        else '<rect x="42" y="52" width="48" height="6" rx="3" fill="#465963"/>'
        '<rect x="42" y="66" width="48" height="6" rx="3" fill="#748894"/>'
        '<rect x="42" y="80" width="48" height="6" rx="3" fill="#748894"/>'
        '<rect x="42" y="94" width="30" height="6" rx="3" fill="#748894"/>'
    )
    return _doc_sheet("#4e6573", "#32444f", lines, small)


def icon_file_doc(small: bool = False, theme: str = "dark") -> str:
    lines = (
        '<rect x="42" y="54" width="46" height="8" rx="4" fill="#2968a8"/>'
        '<rect x="42" y="72" width="46" height="8" rx="4" fill="#668cb5"/>'
        '<rect x="42" y="90" width="32" height="8" rx="4" fill="#668cb5"/>'
        if small
        else '<rect x="42" y="52" width="48" height="6.5" rx="3.25" fill="#2968a8"/>'
        '<rect x="42" y="66" width="48" height="6" rx="3" fill="#6d92ba"/>'
        '<rect x="42" y="80" width="48" height="6" rx="3" fill="#6d92ba"/>'
        '<rect x="42" y="94" width="32" height="6" rx="3" fill="#6d92ba"/>'
    )
    return _doc_sheet("#2968a8", "#1a4675", lines, small)


def icon_file_table(small: bool = False, theme: str = "dark") -> str:
    grid = (
        '<rect x="42" y="54" width="20" height="18" rx="3" fill="#1f8f60"/>'
        '<rect x="68" y="54" width="22" height="18" rx="3" fill="#68b895"/>'
        '<rect x="42" y="78" width="20" height="18" rx="3" fill="#68b895"/>'
        '<rect x="68" y="78" width="22" height="18" rx="3" fill="#9bd4bb"/>'
    )
    return _doc_sheet("#1f8f60", "#115d3e", grid, small)


def icon_file_slideshow(small: bool = False, theme: str = "dark") -> str:
    bars = (
        '<rect x="44" y="74" width="12" height="22" rx="3" fill="#e06d38"/>'
        '<rect x="61" y="58" width="12" height="38" rx="3" fill="#e06d38"/>'
        '<rect x="78" y="66" width="12" height="30" rx="3" fill="#eb9b73"/>'
    )
    return _doc_sheet("#e06d38", "#a84a1e", bars, small)


def icon_file_image(small: bool = False, theme: str = "dark") -> str:
    body = (
        '<rect x="40" y="50" width="52" height="46" rx="6" fill="#3da3ad"/>'
        '<circle cx="77" cy="63" r="6.5" fill="#ffd269"/>'
        '<path d="M40 96l17-22 14 14 9-9 12 17z" fill="#185a63"/>'
    )
    return _doc_sheet("#25737d", "#154954", body, small)


def icon_file_video(small: bool = False, theme: str = "dark") -> str:
    body = '<path d="M54 57c0-3 3.2-4.8 5.8-3.2l23 14.5c2.4 1.5 2.4 5 0 6.5l-23 14.5c-2.6 1.6-5.8-.3-5.8-3.2V57z" fill="#5b4899"/>'
    return _doc_sheet("#5b4899", "#37286b", body, small)


def icon_file_audio(small: bool = False, theme: str = "dark") -> str:
    body = (
        '<path d="M58 84V57l24-6v25" stroke="#b53d6c" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round"/>'
        '<circle cx="52" cy="86" r="8" fill="#b53d6c"/>'
        '<circle cx="76" cy="78" r="8" fill="#b53d6c"/>'
    )
    return _doc_sheet("#b53d6c", "#7a2146", body, small)


def icon_file_archive(small: bool = False, theme: str = "dark") -> str:
    body = (
        '<rect x="59" y="48" width="12" height="8" rx="2" fill="#9e6d3b"/>'
        '<rect x="59" y="62" width="12" height="8" rx="2" fill="#9e6d3b"/>'
        '<rect x="55" y="76" width="20" height="22" rx="5" fill="#7d5228"/>'
        '<rect x="61" y="84" width="8" height="7" rx="2" fill="#fbfdfd"/>'
    )
    return _doc_sheet("#9e6d3b", "#6e4721", body, small)


# ---------------------------------------------------------------------------
# 5. WI-FI STATES (Free-form architectural glyphs, dark & light themes)
# ---------------------------------------------------------------------------

def _wifi_glyph(bars: int, offline: bool = False, small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    m_col, m_op = _muted(theme)
    sw = 13 if small else 10.5

    def arc(d: str, active: bool) -> str:
        if active:
            return f'<path d="{d}" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>'
        return f'<path d="{d}" stroke="{m_col}" stroke-opacity="{m_op}" stroke-width="{sw}" stroke-linecap="round"/>'

    if small:
        # 2 arcs + dot for crisp 16/24 px legibility (bars=3 dims outer arc slightly)
        if bars == 3 and not offline:
            a1 = f'<path d="M16 49.5A68 68 0 0 1 112 49.5" stroke="{ink}" stroke-opacity="0.55" stroke-width="{sw}" stroke-linecap="round"/>'
        else:
            a1 = arc("M16 49.5A68 68 0 0 1 112 49.5", bars >= 4 and not offline)
        a2 = arc("M33 69A44 44 0 0 1 95 69", bars >= 2 and not offline)
        a3 = ""
    else:
        a1 = arc("M16 49.5A68 68 0 0 1 112 49.5", bars >= 4 and not offline)
        a2 = arc("M33 69A44 44 0 0 1 95 69", bars >= 3 and not offline)
        a3 = arc("M49 87.5A22 22 0 0 1 79 87.5", bars >= 2 and not offline)

    dot_y = 96 if small else 103
    dot_r = 10 if small else 8.5
    if offline or bars == 0:
        dot = f'<circle cx="64" cy="{dot_y}" r="{dot_r}" fill="{m_col}" fill-opacity="0.45"/>'
    elif bars == 1:
        dot = f'<circle cx="64" cy="{dot_y}" r="{dot_r}" fill="#e06d38"/>'
    else:
        dot = f'<circle cx="64" cy="{dot_y}" r="{dot_r}" fill="#23a566"/>'

    slash = (
        f'<path d="M24 104L104 24" stroke="#e05246" stroke-width="{sw}" stroke-linecap="round"/>'
        if offline
        else ""
    )
    return _free(f"{a1}{a2}{a3}{dot}{slash}")


def icon_wifi_excellent(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(4, False, small, theme)


def icon_wifi_good(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(3, False, small, theme)


def icon_wifi_ok(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(2, False, small, theme)


def icon_wifi_weak(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(1, False, small, theme)


def icon_wifi_none(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(0, False, small, theme)


def icon_wifi_offline(small: bool = False, theme: str = "dark") -> str:
    return _wifi_glyph(0, True, small, theme)


# ---------------------------------------------------------------------------
# 6. PANEL, TRAY & SYSTEM GLYPHS (Free-form architectural glyphs)
# ---------------------------------------------------------------------------

def icon_application_menu(small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    sw = 12 if small else 10
    return _free(
        f'<path d="M24 36h80M24 64h80M24 92h80" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>'
    )


def icon_system_shutdown(small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    sw = 12 if small else 10
    return _free(
        f'<path d="M64 20v38" stroke="#e05246" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<path d="M90 36a38 38 0 1 1-52 0" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>'
    )


def icon_system_lock_screen(small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    sw = 11 if small else 9.5
    return _free(
        f'<path d="M42 56V42a22 22 0 0 1 44 0v14" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>'
        f'<rect x="28" y="56" width="72" height="54" rx="12" fill="{ink}"/>'
        f'<circle cx="64" cy="83" r="7" fill="#23a566"/>'
    )


def _audio_glyph(level: int, small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    sw = 11 if small else 9
    speaker = f'<path d="M18 48h20l26-22v76L38 80H18a6 6 0 0 1-6-6V54a6 6 0 0 1 6-6z" fill="{ink}"/>'
    if level == 0:
        waves = f'<path d="M80 48l30 32M110 48L80 80" stroke="#e05246" stroke-width="{sw}" stroke-linecap="round"/>'
    elif level == 1:
        waves = f'<path d="M82 48a22 22 0 0 1 0 32" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>'
    else:
        w2 = "" if small else f'<path d="M97 34a42 42 0 0 1 0 60" stroke="#23a566" stroke-width="{sw}" stroke-linecap="round"/>'
        waves = f'<path d="M81 48a22 22 0 0 1 0 32" stroke="{ink}" stroke-width="{sw}" stroke-linecap="round"/>{w2}'
    return _free(speaker + waves)


def icon_audio_high(small: bool = False, theme: str = "dark") -> str:
    return _audio_glyph(2, small, theme)


def icon_audio_medium(small: bool = False, theme: str = "dark") -> str:
    return _audio_glyph(1, small, theme)


def icon_audio_muted(small: bool = False, theme: str = "dark") -> str:
    return _audio_glyph(0, small, theme)


def _battery_glyph(fill_w: int, fill_col: str, charging: bool = False, small: bool = False, theme: str = "dark") -> str:
    ink = _ink(theme)
    sw = 9 if small else 7.5
    cap = f'<rect x="108" y="48" width="10" height="32" rx="4" fill="{ink}"/>'
    shell = f'<rect x="14" y="34" width="88" height="60" rx="12" stroke="{ink}" stroke-width="{sw}"/>'
    bar = f'<rect x="24" y="44" width="{fill_w}" height="40" rx="6" fill="{fill_col}"/>' if fill_w > 0 else ""
    bolt_outline = "#161a19" if theme == "dark" else "#fafbfb"
    bolt = (
        f'<path d="M62 24L40 66h18l-6 38 28-46H62z" fill="#23a566" stroke="{bolt_outline}" stroke-width="3" stroke-linejoin="round"/>'
        if charging
        else ""
    )
    return _free(shell + cap + bar + bolt)


def icon_battery_full(small: bool = False, theme: str = "dark") -> str:
    return _battery_glyph(68, "#23a566", False, small, theme)


def icon_battery_low(small: bool = False, theme: str = "dark") -> str:
    return _battery_glyph(22, "#e06d38", False, small, theme)


def icon_battery_charging(small: bool = False, theme: str = "dark") -> str:
    return _battery_glyph(48, "#23a566", True, small, theme)


def icon_drive_harddisk(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("drv")
    defs = (
        f'<linearGradient id="{gid}d" x1="20" y1="24" x2="108" y2="104" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#c8d4db"/><stop offset="1" stop-color="#8b9ba6"/>'
        "</linearGradient>"
    )
    return _free(
        f'<path d="M24 34a10 10 0 0 1 10-8h60a10 10 0 0 1 10 8l8 46H16l8-46z" fill="url(#{gid}d)"/>'
        '<rect x="16" y="76" width="96" height="30" rx="10" fill="#46545e"/>'
        '<rect x="16" y="74" width="96" height="28" rx="10" fill="#5c6d78"/>'
        '<circle cx="92" cy="88" r="6" fill="#2bc47e"/>',
        defs,
    )


def icon_drive_removable(small: bool = False, theme: str = "dark") -> str:
    gid = _uid("usb")
    defs = (
        f'<linearGradient id="{gid}u" x1="36" y1="42" x2="92" y2="114" gradientUnits="userSpaceOnUse">'
        '<stop offset="0" stop-color="#4e616e"/><stop offset="1" stop-color="#2a363e"/>'
        "</linearGradient>"
    )
    return _free(
        '<rect x="44" y="14" width="40" height="32" rx="4" fill="#c8d4db"/>'
        '<rect x="52" y="24" width="8" height="10" rx="2" fill="#52626d"/>'
        '<rect x="68" y="24" width="8" height="10" rx="2" fill="#52626d"/>'
        '<rect x="32" y="44" width="64" height="72" rx="12" fill="#182026"/>'
        f'<rect x="32" y="42" width="64" height="70" rx="12" fill="url(#{gid}u)"/>'
        '<circle cx="64" cy="77" r="9" fill="#2bc47e"/>',
        defs,
    )


# Registry: canonical icon name -> (generator_fn, theme_dependent)
ICONS: dict[str, tuple[Callable[..., str], bool]] = {
    # Applications (20)
    "settings": (icon_settings, False),
    "files": (icon_files, False),
    "store": (icon_store, False),
    "calculator": (icon_calculator, False),
    "calendar": (icon_calendar, False),
    "notes": (icon_notes, False),
    "pdf": (icon_pdf, False),
    "photos": (icon_photos, False),
    "player": (icon_player, False),
    "screenshot": (icon_screenshot, False),
    "performance": (icon_performance, False),
    "clock": (icon_clock, False),
    "installer": (icon_installer, False),
    "downloads": (icon_downloads, False),
    "web": (icon_web, False),
    "mail": (icon_mail, False),
    "music": (icon_music, False),
    "terminal": (icon_terminal, False),
    "archive": (icon_archive, False),
    "painting": (icon_painting, False),
    # Folders & Places (9)
    "folder": (icon_folder, False),
    "folder-home": (icon_folder_home, False),
    "folder-desktop": (icon_folder_desktop, False),
    "folder-documents": (icon_folder_documents, False),
    "folder-download": (icon_folder_download, False),
    "folder-music": (icon_folder_music, False),
    "folder-pictures": (icon_folder_pictures, False),
    "folder-videos": (icon_folder_videos, False),
    "folder-network": (icon_folder_network, False),
    # Trash (2)
    "user-trash": (icon_user_trash, False),
    "user-trash-full": (icon_user_trash_full, False),
    # File / MIME Types (9)
    "file": (icon_file, False),
    "file-text": (icon_file_text, False),
    "file-doc": (icon_file_doc, False),
    "file-table": (icon_file_table, False),
    "file-slideshow": (icon_file_slideshow, False),
    "file-image": (icon_file_image, False),
    "file-video": (icon_file_video, False),
    "file-audio": (icon_file_audio, False),
    "file-archive": (icon_file_archive, False),
    # Wi-Fi States (6, dark + light)
    "wifi-excellent": (icon_wifi_excellent, True),
    "wifi-good": (icon_wifi_good, True),
    "wifi-ok": (icon_wifi_ok, True),
    "wifi-weak": (icon_wifi_weak, True),
    "wifi-none": (icon_wifi_none, True),
    "wifi-offline": (icon_wifi_offline, True),
    # Panel, Tray & System (11; 9 theme-dependent + 2 drives)
    "application-menu": (icon_application_menu, True),
    "system-shutdown": (icon_system_shutdown, True),
    "system-lock-screen": (icon_system_lock_screen, True),
    "audio-volume-high": (icon_audio_high, True),
    "audio-volume-medium": (icon_audio_medium, True),
    "audio-volume-muted": (icon_audio_muted, True),
    "battery-full": (icon_battery_full, True),
    "battery-low": (icon_battery_low, True),
    "battery-charging": (icon_battery_charging, True),
    "drive-harddisk": (icon_drive_harddisk, False),
    "drive-removable-media": (icon_drive_removable, False),
}
