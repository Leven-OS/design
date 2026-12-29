// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later AND CC-BY-SA-4.0
// Direction A: "Sculpted Objects" — free-form tactile silhouettes with layered depth,
// soft top-left lighting, and optical simplification for 16/24 px.

(function (root) {
  let uidCounter = 0;
  const uid = (p) => `da_${p}_${++uidCounter}`;

  const wrap = (body, defs = "") =>
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="100%" height="100%" fill="none">` +
    (defs ? `<defs>${defs}</defs>` : "") +
    body +
    `</svg>`;

  // Helper: build a smooth precision gear path with chamfered/tapered teeth
  function gearPath(cx, cy, rOuter, rInner, teeth, toothTopDeg, toothBaseDeg) {
    const step = 360 / teeth;
    const rad = (d) => ((d - 90) * Math.PI) / 180;
    const pt = (r, d) => [
      +(cx + r * Math.cos(rad(d))).toFixed(2),
      +(cy + r * Math.sin(rad(d))).toFixed(2),
    ];
    let d = "";
    for (let i = 0; i < teeth; i++) {
      const mid = i * step;
      const p1 = pt(rInner, mid - toothBaseDeg / 2);
      const p2 = pt(rOuter, mid - toothTopDeg / 2);
      const p3 = pt(rOuter, mid + toothTopDeg / 2);
      const p4 = pt(rInner, mid + toothBaseDeg / 2);
      const nextMid = (i + 1) * step;
      const p5 = pt(rInner, nextMid - toothBaseDeg / 2);
      d += i === 0 ? `M${p1[0]} ${p1[1]}` : `L${p1[0]} ${p1[1]}`;
      d += `L${p2[0]} ${p2[1]}A${rOuter} ${rOuter} 0 0 1 ${p3[0]} ${p3[1]}L${p4[0]} ${p4[1]}`;
      d += `A${rInner} ${rInner} 0 0 1 ${p5[0]} ${p5[1]}`;
    }
    return d + "Z";
  }

  const icons = {
    // 1. Settings: Precision-machined brushed-titanium gear, recessed slate ring, emerald bearing
    settings({ small = false } = {}) {
      const id = uid("set");
      const teeth = small ? 6 : 8;
      const outer = gearPath(64, 62, 54, 41.5, teeth, small ? 18 : 13.5, small ? 27 : 21.5);
      const rim = gearPath(64, 65.5, 54, 41.5, teeth, small ? 18 : 13.5, small ? 27 : 21.5);
      const defs = `
        <linearGradient id="${id}m" x1="20" y1="10" x2="108" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#cfd9df"/>
          <stop offset="0.48" stop-color="#93a3ae"/>
          <stop offset="1" stop-color="#5a6a75"/>
        </linearGradient>
        <linearGradient id="${id}edge" x1="64" y1="10" x2="64" y2="122" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#60707a"/>
          <stop offset="1" stop-color="#354149"/>
        </linearGradient>
        <linearGradient id="${id}well" x1="64" y1="30" x2="64" y2="96" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#28333a"/>
          <stop offset="1" stop-color="#485761"/>
        </linearGradient>
        <linearGradient id="${id}hub" x1="48" y1="42" x2="82" y2="86" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#35c481"/>
          <stop offset="1" stop-color="#147a4c"/>
        </linearGradient>
      `;
      return wrap(
        `
        <path d="${rim}" fill="url(#${id}edge)"/>
        <path d="${outer}" fill="url(#${id}m)" stroke="#ffffff" stroke-opacity="0.45" stroke-width="${small ? 1.5 : 1.2}"/>
        <circle cx="64" cy="62" r="${small ? 27 : 29}" fill="url(#${id}well)"/>
        ${small ? "" : `<circle cx="64" cy="62" r="24" fill="none" stroke="#8fa1ad" stroke-opacity="0.35" stroke-width="1.5"/>`}
        <circle cx="64" cy="62" r="${small ? 17 : 18.5}" fill="url(#${id}hub)"/>
        <circle cx="64" cy="62" r="${small ? 8.5 : 9}" fill="#1a2429"/>
        <circle cx="64" cy="62" r="${small ? 8.5 : 9}" fill="none" stroke="#9cf5c4" stroke-opacity="0.55" stroke-width="${small ? 2 : 1.5}"/>
      `,
        defs
      );
    },

    // 2. Files: Sculpted upright file organizer / cabinet folio (distinct from plain folder!)
    files({ small = false } = {}) {
      const id = uid("fil");
      const defs = `
        <linearGradient id="${id}back" x1="20" y1="12" x2="108" y2="112" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#3b6ea5"/>
          <stop offset="1" stop-color="#214670"/>
        </linearGradient>
        <linearGradient id="${id}tab1" x1="24" y1="22" x2="96" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#ffcf66"/>
          <stop offset="1" stop-color="#e39a24"/>
        </linearGradient>
        <linearGradient id="${id}tab2" x1="30" y1="34" x2="102" y2="68" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#eef5f9"/>
          <stop offset="1" stop-color="#cfdce6"/>
        </linearGradient>
        <linearGradient id="${id}front" x1="16" y1="48" x2="112" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#5897d6"/>
          <stop offset="0.65" stop-color="#3572b3"/>
          <stop offset="1" stop-color="#23548c"/>
        </linearGradient>
      `;
      return wrap(
        `
        <rect x="16" y="18" width="96" height="98" rx="14" fill="#183454"/>
        <rect x="16" y="14" width="96" height="98" rx="14" fill="url(#${id}back)"/>
        <path d="M26 30a8 8 0 0 1 8-8h26l8 8h26a8 8 0 0 1 8 8v26H26V30z" fill="url(#${id}tab1)"/>
        <rect x="24" y="38" width="80" height="34" rx="7" fill="url(#${id}tab2)"/>
        <path d="M12 58a10 10 0 0 1 10-10h24l7 8h53a10 10 0 0 1 10 10v38a14 14 0 0 1-14 14H26a14 14 0 0 1-14-14V58z" fill="#1b416e"/>
        <path d="M12 55a10 10 0 0 1 10-10h24l7 8h53a10 10 0 0 1 10 10v37a14 14 0 0 1-14 14H26a14 14 0 0 1-14-14V55z" fill="url(#${id}front)"/>
        <path d="M22 45.8h23.5l7 8H106" stroke="#ffffff" stroke-opacity="0.38" stroke-width="1.5" fill="none"/>
        ${
          small
            ? `<rect x="44" y="76" width="40" height="10" rx="5" fill="#e6f2ff" fill-opacity="0.9"/>`
            : `<rect x="44" y="75" width="40" height="11" rx="5.5" fill="#183c66" fill-opacity="0.45"/>
               <rect x="46" y="77" width="36" height="7" rx="3.5" fill="#e6f2ff"/>`
        }
      `,
        defs
      );
    },

    // 3. Store: Sculpted emerald tote bag with curved brushed-metal handle & crisp download emblem
    store({ small = false } = {}) {
      const id = uid("sto");
      const defs = `
        <linearGradient id="${id}bag" x1="20" y1="36" x2="108" y2="118" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#2cc07e"/>
          <stop offset="0.55" stop-color="#198f5c"/>
          <stop offset="1" stop-color="#0f6441"/>
        </linearGradient>
        <linearGradient id="${id}flap" x1="64" y1="36" x2="64" y2="56" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#48d896"/>
          <stop offset="1" stop-color="#22a56b"/>
        </linearGradient>
        <linearGradient id="${id}hdl" x1="44" y1="12" x2="84" y2="48" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#b4c6bf"/>
          <stop offset="1" stop-color="#6c827a"/>
        </linearGradient>
      `;
      return wrap(
        `
        <path d="M44 46V32c0-11 9-19 20-19s20 8 20 19v14" stroke="url(#${id}hdl)" stroke-width="${small ? 10 : 8.5}" stroke-linecap="round"/>
        <path d="M21 44a6 6 0 0 1 6-5h74a6 6 0 0 1 6 5l6 62a13 13 0 0 1-13 14H28a13 13 0 0 1-13-14l6-62z" fill="#0b4a30"/>
        <path d="M21 41a6 6 0 0 1 6-5h74a6 6 0 0 1 6 5l6 62a13 13 0 0 1-13 14H28a13 13 0 0 1-13-14l6-62z" fill="url(#${id}bag)"/>
        <path d="M27 36h74a6 6 0 0 1 6 5l1.5 14H19.5L21 41a6 6 0 0 1 6-5z" fill="url(#${id}flap)" opacity="0.55"/>
        <circle cx="44" cy="48" r="${small ? 4.5 : 4}" fill="#0c4f34"/>
        <circle cx="84" cy="48" r="${small ? 4.5 : 4}" fill="#0c4f34"/>
        <path d="M64 62v28M50 78l14 14 14-14" stroke="#ffffff" stroke-width="${small ? 9.5 : 7.5}" stroke-linecap="round" stroke-linejoin="round"/>
        ${small ? "" : `<rect x="46" y="101" width="36" height="5" rx="2.5" fill="#9cf5c4" fill-opacity="0.85"/>`}
      `,
        defs
      );
    },

    // 4. Calculator: Upright sculpted anodized desk calculator with sage-mint display & terracotta '='
    calculator({ small = false } = {}) {
      const id = uid("cal");
      const defs = `
        <linearGradient id="${id}body" x1="22" y1="8" x2="106" y2="120" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#4e5961"/>
          <stop offset="1" stop-color="#2b3338"/>
        </linearGradient>
        <linearGradient id="${id}lcd" x1="32" y1="20" x2="96" y2="48" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#c6edd7"/>
          <stop offset="1" stop-color="#9ad7b6"/>
        </linearGradient>
        <linearGradient id="${id}eq" x1="78" y1="76" x2="98" y2="108" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#f2884b"/>
          <stop offset="1" stop-color="#d65d28"/>
        </linearGradient>
      `;
      let keys = "";
      if (small) {
        // Simplified 2x2 + tall '=' for razor-sharp 16/24 px reading
        keys = `
          <rect x="31" y="58" width="19" height="18" rx="4.5" fill="#e6ecef"/>
          <rect x="55" y="58" width="19" height="18" rx="4.5" fill="#e6ecef"/>
          <rect x="31" y="82" width="19" height="18" rx="4.5" fill="#e6ecef"/>
          <rect x="55" y="82" width="19" height="18" rx="4.5" fill="#e6ecef"/>
          <rect x="79" y="58" width="18" height="42" rx="5" fill="url(#${id}eq)"/>
        `;
      } else {
        // 3x3 tactile keys + tall terracotta '='
        for (let r = 0; r < 3; r++) {
          for (let c = 0; c < 3; c++) {
            const x = 31 + c * 22;
            const y = 57 + r * 18;
            if (c === 2 && r >= 1) continue;
            const fill = c === 2 ? "#7a8894" : "#e9eff2";
            keys += `<rect x="${x}" y="${y}" width="18" height="14" rx="4" fill="${fill}"/>`;
          }
        }
        keys += `<rect x="75" y="75" width="22" height="32" rx="5" fill="url(#${id}eq)"/>`;
        keys += `<path d="M81 88h10M81 95h10" stroke="#ffffff" stroke-width="2.8" stroke-linecap="round"/>`;
      }
      return wrap(
        `
        <rect x="20" y="13" width="88" height="107" rx="15" fill="#1c2226"/>
        <rect x="20" y="9" width="88" height="107" rx="15" fill="url(#${id}body)" stroke="#ffffff" stroke-opacity="0.16" stroke-width="1.2"/>
        <rect x="31" y="21" width="66" height="26" rx="6" fill="url(#${id}lcd)"/>
        <rect x="64" y="30" width="25" height="7" rx="3.5" fill="#1f4c38" fill-opacity="0.8"/>
        ${keys}
      `,
        defs
      );
    },

    // 5. Calendar: Sculpted desk flip-calendar with twin metallic rings, coral-red header, crisp '28'
    calendar({ small = false } = {}) {
      const id = uid("cld");
      const defs = `
        <linearGradient id="${id}top" x1="16" y1="22" x2="112" y2="52" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#e35d52"/>
          <stop offset="1" stop-color="#bf3c34"/>
        </linearGradient>
        <linearGradient id="${id}page" x1="64" y1="48" x2="64" y2="114" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#ffffff"/>
          <stop offset="1" stop-color="#e4eae8"/>
        </linearGradient>
        <linearGradient id="${id}ring" x1="0" y1="10" x2="0" y2="34" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#eef3f5"/>
          <stop offset="1" stop-color="#8b9aa3"/>
        </linearGradient>
      `;
      return wrap(
        `
        <rect x="16" y="26" width="96" height="92" rx="14" fill="#9ea9a8"/>
        <rect x="16" y="22" width="96" height="92" rx="14" fill="url(#${id}page)"/>
        <path d="M16 36a14 14 0 0 1 14-14h68a14 14 0 0 1 14 14v16H16V36z" fill="url(#${id}top)"/>
        <rect x="36" y="10" width="11" height="24" rx="5.5" fill="url(#${id}ring)"/>
        <rect x="81" y="10" width="11" height="24" rx="5.5" fill="url(#${id}ring)"/>
        ${
          small
            ? `<text x="64" y="99" text-anchor="middle" font-family="Sora, sans-serif" font-weight="600" font-size="48" fill="#1d282c">28</text>`
            : `<text x="64" y="96" text-anchor="middle" font-family="Sora, sans-serif" font-weight="500" font-size="44" letter-spacing="-1.5" fill="#1d282c">28</text>`
        }
      `,
        defs
      );
    },

    // 6. Folder: Warm honey-amber sculpted folder with raised tab & subtle white sheet peeking
    folder({ small = false } = {}) {
      const id = uid("fld");
      const defs = `
        <linearGradient id="${id}back" x1="14" y1="20" x2="114" y2="86" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#e09a24"/>
          <stop offset="1" stop-color="#bd7710"/>
        </linearGradient>
        <linearGradient id="${id}front" x1="14" y1="42" x2="114" y2="112" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#ffd166"/>
          <stop offset="0.55" stop-color="#f5b73b"/>
          <stop offset="1" stop-color="#de961e"/>
        </linearGradient>
      `;
      return wrap(
        `
        <path d="M14 34a11 11 0 0 1 11-11h24a10 10 0 0 1 7.6 3.5l5.4 6.5H103a11 11 0 0 1 11 11v56a11 11 0 0 1-11 11H25a11 11 0 0 1-11-11V34z" fill="url(#${id}back)"/>
        ${small ? "" : `<rect x="24" y="38" width="80" height="18" rx="4" fill="#fffdf8" fill-opacity="0.92"/>`}
        <path d="M12 52a10 10 0 0 1 10-10h84a10 10 0 0 1 10 10v50a12 12 0 0 1-12 12H24a12 12 0 0 1-12-12V52z" fill="#b36d0c"/>
        <path d="M12 49a10 10 0 0 1 10-10h84a10 10 0 0 1 10 10v50a12 12 0 0 1-12 12H24a12 12 0 0 1-12-12V49z" fill="url(#${id}front)"/>
        <path d="M22 40h84" stroke="#fff6db" stroke-opacity="0.6" stroke-width="1.8" stroke-linecap="round"/>
      `,
        defs
      );
    },

    // 7. Wi-Fi: Layered tactile emerald-teal signal arcs (high contrast on both dark & light)
    wifi({ small = false } = {}) {
      const id = uid("wif");
      const sw = small ? 13.5 : 11;
      const defs = `
        <linearGradient id="${id}a1" x1="14" y1="24" x2="114" y2="68" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#34c786"/>
          <stop offset="1" stop-color="#178c5c"/>
        </linearGradient>
        <linearGradient id="${id}a2" x1="30" y1="48" x2="98" y2="82" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#2bb879"/>
          <stop offset="1" stop-color="#137d51"/>
        </linearGradient>
        <linearGradient id="${id}dot" x1="54" y1="88" x2="74" y2="110" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#40d492"/>
          <stop offset="1" stop-color="#168356"/>
        </linearGradient>
      `;
      return wrap(
        `
        <path d="M16 49.5A68 68 0 0 1 112 49.5" stroke="url(#${id}a1)" stroke-width="${sw}" stroke-linecap="round"/>
        <path d="M33 69A44 44 0 0 1 95 69" stroke="url(#${id}a2)" stroke-width="${sw}" stroke-linecap="round"/>
        ${small ? "" : `<path d="M49 87.5A22 22 0 0 1 79 87.5" stroke="url(#${id}a2)" stroke-width="${sw}" stroke-linecap="round"/>`}
        <circle cx="64" cy="${small ? 96 : 103}" r="${small ? 10 : 8.5}" fill="url(#${id}dot)"/>
      `,
        defs
      );
    },

    // 8. Trash: Tapered brushed-titanium bin with curved lid & sculpted vertical ribs (visible on dark & light!)
    trash({ small = false } = {}) {
      const id = uid("trs");
      const defs = `
        <linearGradient id="${id}body" x1="26" y1="36" x2="102" y2="116" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#c6d2d8"/>
          <stop offset="0.5" stop-color="#9aaab3"/>
          <stop offset="1" stop-color="#6b7c86"/>
        </linearGradient>
        <linearGradient id="${id}lid" x1="20" y1="22" x2="108" y2="38" gradientUnits="userSpaceOnUse">
          <stop offset="0" stop-color="#cbd7dd"/>
          <stop offset="1" stop-color="#8596a0"/>
        </linearGradient>
      `;
      return wrap(
        `
        <path d="M48 25v-6a6 6 0 0 1 6-6h20a6 6 0 0 1 6 6v6" stroke="#8d9ca6" stroke-width="${small ? 8 : 6.5}" stroke-linecap="round"/>
        <path d="M27 38h74l-7.5 72a11 11 0 0 1-11 10H45.5a11 11 0 0 1-11-10L27 38z" fill="#596872"/>
        <path d="M27 36h74l-7.5 71a11 11 0 0 1-11 10H45.5a11 11 0 0 1-11-10L27 36z" fill="url(#${id}body)"/>
        <rect x="20" y="23" width="88" height="13" rx="6.5" fill="url(#${id}lid)" stroke="#ffffff" stroke-opacity="0.45" stroke-width="1"/>
        ${
          small
            ? `<path d="M51 54l2 44M77 54l-2 44" stroke="#4f5f69" stroke-width="7.5" stroke-linecap="round"/>`
            : `<path d="M47 52l2.5 48M64 52v48M81 52l-2.5 48" stroke="#51616b" stroke-opacity="0.7" stroke-width="6.5" stroke-linecap="round"/>`
        }
      `,
        defs
      );
    },
  };

  root.DIRECTION_A = icons;
})(window);
