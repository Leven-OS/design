// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later AND CC-BY-SA-4.0
// Direction B: "Architectural Tiles" — calm unified matte-anodized tiles for apps
// (matching Leven OS's 8 px corner language), paired with crisp free-form places & glyphs.

(function (root) {
  let uidCounter = 0;
  const uid = (p) => `db_${p}_${++uidCounter}`;

  // Unified architectural matte tile (rx=24 on 128 grid -> proportional to Leven's 8/48 radius)
  function tile(topCol, botCol, bevelCol, body, extraDefs = "") {
    const id = uid("t");
    return (
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="100%" height="100%" fill="none">` +
      `<defs>` +
      `<linearGradient id="${id}bg" x1="64" y1="8" x2="64" y2="120" gradientUnits="userSpaceOnUse">` +
      `<stop offset="0" stop-color="${topCol}"/><stop offset="1" stop-color="${botCol}"/>` +
      `</linearGradient>` +
      `<clipPath id="${id}cp"><rect x="8" y="8" width="112" height="112" rx="24"/></clipPath>` +
      extraDefs +
      `</defs>` +
      `<rect x="8" y="10" width="112" height="112" rx="24" fill="${bevelCol}"/>` +
      `<rect x="8" y="8" width="112" height="112" rx="24" fill="url(#${id}bg)"/>` +
      `<g clip-path="url(#${id}cp)">${body}</g>` +
      `<rect x="8.75" y="8.75" width="110.5" height="110.5" rx="23.25" stroke="#ffffff" stroke-opacity="0.16" stroke-width="1.5"/>` +
      `</svg>`
    );
  }

  function free(body, defs = "") {
    return (
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="100%" height="100%" fill="none">` +
      (defs ? `<defs>${defs}</defs>` : "") +
      body +
      `</svg>`
    );
  }

  function lobeGear(cx, cy, rOuter, rInner, teeth, topDeg, baseDeg) {
    const step = 360 / teeth;
    const rad = (d) => ((d - 90) * Math.PI) / 180;
    const pt = (r, d) => [
      +(cx + r * Math.cos(rad(d))).toFixed(2),
      +(cy + r * Math.sin(rad(d))).toFixed(2),
    ];
    let d = "";
    for (let i = 0; i < teeth; i++) {
      const mid = i * step;
      const p1 = pt(rInner, mid - baseDeg / 2);
      const p2 = pt(rOuter, mid - topDeg / 2);
      const p3 = pt(rOuter, mid + topDeg / 2);
      const p4 = pt(rInner, mid + baseDeg / 2);
      const p5 = pt(rInner, (i + 1) * step - baseDeg / 2);
      d += i === 0 ? `M${p1[0]} ${p1[1]}` : `L${p1[0]} ${p1[1]}`;
      d += `L${p2[0]} ${p2[1]}A${rOuter} ${rOuter} 0 0 1 ${p3[0]} ${p3[1]}L${p4[0]} ${p4[1]}`;
      d += `A${rInner} ${rInner} 0 0 1 ${p5[0]} ${p5[1]}`;
    }
    return d + "Z";
  }

  const icons = {
    // 1. Settings: Deep graphite-slate matte tile + precision satin-silver 6-lobe gear + emerald center
    settings({ small = false } = {}) {
      const id = uid("set");
      const gear = lobeGear(64, 64, 41, 31, 6, 17, 27);
      const defs = `
        <linearGradient id="${id}g" x1="34" y1="24" x2="94" y2="104" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#f2f6f8"/>
          <stop offset="1" stop-color="#b4c2cb"/>
        </linearGradient>
      `;
      return tile(
        "#38434a",
        "#222a2f",
        "#151b1e",
        `
        <circle cx="64" cy="64" r="46" fill="#000000" fill-opacity="0.18"/>
        <path d="${gear}" fill="url(#${id}g)"/>
        <circle cx="64" cy="64" r="${small ? 18 : 19}" fill="#283238"/>
        <circle cx="64" cy="64" r="${small ? 9.5 : 10}" fill="#2bc47e"/>
      `,
        defs
      );
    },

    // 2. Files: Deep slate-blue matte tile + crisp layered double-folder emblem in ivory & warm gold
    files({ small = false } = {}) {
      const id = uid("fil");
      const defs = `
        <linearGradient id="${id}f" x1="28" y1="48" x2="100" y2="98" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#ffd470"/>
          <stop offset="1" stop-color="#e8a229"/>
        </linearGradient>
      `;
      return tile(
        "#345f8f",
        "#1f3f66",
        "#152c47",
        `
        <path d="M28 42a8 8 0 0 1 8-8h19l7 7h30a8 8 0 0 1 8 8v38a9 9 0 0 1-9 9H37a9 9 0 0 1-9-9V42z" fill="#e9f1f7" fill-opacity="0.92"/>
        <path d="M26 53a8 8 0 0 1 8-8h60a8 8 0 0 1 8 8v34a9 9 0 0 1-9 9H35a9 9 0 0 1-9-9V53z" fill="url(#${id}f)"/>
        ${small ? "" : `<rect x="48" y="67" width="32" height="6" rx="3" fill="#ffffff" fill-opacity="0.65"/>`}
      `,
        defs
      );
    },

    // 3. Store: Deep Leven emerald matte tile + crisp ivory shopping bag & mint download chevron
    store({ small = false } = {}) {
      return tile(
        "#1f8f60",
        "#115d3e",
        "#0a3f29",
        `
        <path d="M47 48V38c0-9.5 7.6-16 17-16s17 6.5 17 16v10" stroke="#9cf5c4" stroke-width="${small ? 8.5 : 7}" stroke-linecap="round"/>
        <path d="M31 48a6 6 0 0 1 6-6h54a6 6 0 0 1 6 6l4 44a10 10 0 0 1-10 11H37a10 10 0 0 1-10-11l4-44z" fill="#f5faf7"/>
        <path d="M64 58v24M52 72l12 12 12-12" stroke="#14754d" stroke-width="${small ? 8.5 : 7}" stroke-linecap="round" stroke-linejoin="round"/>
      `
      );
    },

    // 4. Calculator: Clean architectural quadrant tile (+, -, x on graphite, = on warm terracotta)
    calculator({ small = false } = {}) {
      const sw = small ? 8 : 6.5;
      return tile(
        "#3c454c",
        "#252c31",
        "#181d20",
        `
        <rect x="64" y="64" width="56" height="56" fill="#e06d38"/>
        <path d="M64 8v112M8 64h112" stroke="#1b2125" stroke-width="${small ? 4 : 3}"/>
        <path d="M37 26v22M26 37h22" stroke="#eef3f5" stroke-width="${sw}" stroke-linecap="round"/>
        <path d="M80 37h22" stroke="#eef3f5" stroke-width="${sw}" stroke-linecap="round"/>
        <path d="M29 83l16 16M45 83L29 99" stroke="#eef3f5" stroke-width="${sw}" stroke-linecap="round"/>
        <path d="M80 86h22M80 98h22" stroke="#ffffff" stroke-width="${sw}" stroke-linecap="round"/>
      `
      );
    },

    // 5. Calendar: Crisp ivory architectural tile with cobalt-slate header & bold Sora '28'
    calendar({ small = false } = {}) {
      return tile(
        "#fcfdfd",
        "#e6eceb",
        "#bcc6c5",
        `
        <rect x="8" y="8" width="112" height="36" fill="#2968a8"/>
        <circle cx="36" cy="26" r="${small ? 5 : 4.2}" fill="#e6f1fc"/>
        <circle cx="92" cy="26" r="${small ? 5 : 4.2}" fill="#e6f1fc"/>
        <text x="64" y="${small ? 100 : 97}" text-anchor="middle" font-family="Sora, sans-serif" font-weight="${small ? 600 : 500}" font-size="${small ? 52 : 48}" letter-spacing="-1.5" fill="#1d272c">28</text>
      `
      );
    },

    // 6. Folder (free-form architectural): Sleek muted sand-gold folder with sharp stepped flap
    folder({ small = false } = {}) {
      const id = uid("fld");
      const defs = `
        <linearGradient id="${id}b" x1="12" y1="22" x2="116" y2="96" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#c99b49"/>
          <stop offset="1" stop-color="#a1772f"/>
        </linearGradient>
        <linearGradient id="${id}f" x1="12" y1="40" x2="116" y2="114" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#f2cd7c"/>
          <stop offset="1" stop-color="#d4a246"/>
        </linearGradient>
      `;
      return free(
        `
        <path d="M14 32a10 10 0 0 1 10-10h25l9 10h46a10 10 0 0 1 10 10v56a10 10 0 0 1-10 10H24a10 10 0 0 1-10-10V32z" fill="url(#${id}b)"/>
        <path d="M12 46a8 8 0 0 1 8-8h34l8-6h46a8 8 0 0 1 8 8v60a10 10 0 0 1-10 10H22a10 10 0 0 1-10-10V46z" fill="#946a25"/>
        <path d="M12 44a8 8 0 0 1 8-8h34l8-6h46a8 8 0 0 1 8 8v59a10 10 0 0 1-10 10H22a10 10 0 0 1-10-10V44z" fill="url(#${id}f)"/>
        ${small ? "" : `<path d="M62 31h46" stroke="#fff7e3" stroke-opacity="0.55" stroke-width="1.6" stroke-linecap="round"/>`}
      `,
        defs
      );
    },

    // 7. Wi-Fi (free-form architectural glyph): Adapts ink to light/dark surface, emerald anchor dot
    wifi({ small = false, theme = "dark" } = {}) {
      const ink = theme === "dark" ? "#eef4f1" : "#1c2623";
      const sw = small ? 13 : 10.5;
      return free(`
        <path d="M16 49.5A68 68 0 0 1 112 49.5" stroke="${ink}" stroke-width="${sw}" stroke-linecap="round"/>
        <path d="M33 69A44 44 0 0 1 95 69" stroke="${ink}" stroke-width="${sw}" stroke-linecap="round"/>
        ${small ? "" : `<path d="M49 87.5A22 22 0 0 1 79 87.5" stroke="${ink}" stroke-width="${sw}" stroke-linecap="round"/>`}
        <circle cx="64" cy="${small ? 96 : 103}" r="${small ? 10 : 8.5}" fill="#23a566"/>
      `);
    },

    // 8. Trash (free-form architectural): Clean cylindrical slate-silver bin with floating lid & crisp rim
    trash({ small = false } = {}) {
      const id = uid("trs");
      const defs = `
        <linearGradient id="${id}b" x1="30" y1="36" x2="98" y2="116" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#cdd8de"/>
          <stop offset="1" stop-color="#8797a1"/>
        </linearGradient>
      `;
      return free(
        `
        <rect x="46" y="13" width="36" height="9" rx="4.5" fill="#7c8d97"/>
        <rect x="20" y="24" width="88" height="10" rx="5" fill="#b7c6ce"/>
        <rect x="28" y="40" width="72" height="78" rx="12" fill="#5b6a73"/>
        <rect x="28" y="38" width="72" height="77" rx="12" fill="url(#${id}b)"/>
        <rect x="28" y="38" width="72" height="11" rx="4" fill="#6d7e88" fill-opacity="0.35"/>
        ${
          small
            ? `<path d="M52 60v36M76 60v36" stroke="#3f4e57" stroke-width="7.5" stroke-linecap="round"/>`
            : `<path d="M48 58v40M64 58v40M80 58v40" stroke="#42515a" stroke-opacity="0.65" stroke-width="6" stroke-linecap="round"/>`
        }
      `,
        defs
      );
    },
  };

  root.DIRECTION_B = icons;
})(window);
