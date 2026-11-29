
// Writes the SVG art of the ornamented adhkar themes (owner 2026-11-29) as data for the website:
//   node tools/adhkar_ornaments/build.mjs  ->  apps/web/src/lib/adhkar-ornaments.json
// The app draws the same shapes in apps/mobile/lib/ui/adhkar_ornaments.dart.
import { writeFileSync } from "node:fs";
const ORNAMENTS = {
  gold: {
    pattern: "girih",
    ring: "star",
    bgTop: "#F6E9D3",
    bgBottom: "#EBD3AE",
    pat: "#A8742F",
    patOpacity: 0.16,
    ink: "#3A2A16",
    muted: "#6B5434",
    card: "#FFF8EC",
    cardBorder: "#D9B57E",
    panelTop: "#C98F45",
    panelBottom: "#A66C2B",
    panelInk: "#FFF6E6",
    o1: "#F7DDB0",
    o2: "#E3B26A",
    o3: "#F7DDB0",
    o4: "#FFFFFF",
    accent: "#A66C2B",
    button: "#FFF8EC",
    buttonInk: "#5A3A12",
    tool: "#FBEBD0",
    toolInk: "#7A4F1C",
    dark: false,
  },
  blossom: {
    pattern: "petals",
    ring: "floral",
    bgTop: "#EFE9F7",
    bgBottom: "#E3D8F0",
    pat: "#8E6BB8",
    patOpacity: 0.1,
    ink: "#2E2440",
    muted: "#5A4C70",
    card: "#FBF8FF",
    cardBorder: "#CDB9E6",
    panelTop: "#C79BD3",
    panelBottom: "#B07CC4",
    panelInk: "#2E1F3A",
    o1: "#7C5A99",
    o2: "#FFFFFF",
    o3: "#6F8F72",
    o4: "#E8C86A",
    accent: "#8A5CB0",
    button: "#FFFFFF",
    buttonInk: "#4B2D63",
    tool: "#EADFF6",
    toolInk: "#5E3E80",
    dark: false,
  },
  coral: {
    pattern: "damask",
    ring: "lace",
    bgTop: "#FBF4EA",
    bgBottom: "#F4E6D6",
    pat: "#C4664F",
    patOpacity: 0.12,
    ink: "#3B2620",
    muted: "#6E4A3F",
    card: "#FFFBF6",
    cardBorder: "#E9B9A6",
    panelTop: "#D98572",
    panelBottom: "#BF6650",
    panelInk: "#FFF4EF",
    o1: "#FFE7DE",
    o2: "#F6C0AE",
    o3: "#FFE7DE",
    o4: "#FFFFFF",
    accent: "#B4553F",
    button: "#FFFBF6",
    buttonInk: "#7A3322",
    tool: "#F8E1D6",
    toolInk: "#93442F",
    dark: false,
  },
  indigo: {
    pattern: "arabesque",
    ring: "rosette",
    bgTop: "#15263F",
    bgBottom: "#0E1B2E",
    pat: "#7FA6D6",
    patOpacity: 0.13,
    ink: "#F1F4FA",
    muted: "#C3CEE0",
    card: "#1B3050",
    cardBorder: "#3F6290",
    panelTop: "#123056",
    panelBottom: "#0B2140",
    panelInk: "#F1F4FA",
    o1: "#E6C36A",
    o2: "#2FA39A",
    o3: "#D2566E",
    o4: "#F3E6BD",
    accent: "#E6C36A",
    button: "#F4F1E8",
    buttonInk: "#12284A",
    tool: "#223B60",
    toolInk: "#E6C36A",
    dark: true,
  },
  teal: {
    pattern: "waves",
    ring: "dots",
    bgTop: "#1D5C55",
    bgBottom: "#134540",
    pat: "#BFE9DF",
    patOpacity: 0.1,
    ink: "#F2FBF8",
    muted: "#CBE9E1",
    card: "#226A61",
    cardBorder: "#4E9C90",
    panelTop: "#2B8A7C",
    panelBottom: "#1C6B60",
    panelInk: "#F2FBF8",
    o1: "#E8FFF8",
    o2: "#BFE9DF",
    o3: "#E8FFF8",
    o4: "#FFFFFF",
    accent: "#7FE0C8",
    button: "#F2FBF8",
    buttonInk: "#16514A",
    tool: "#2A7569",
    toolInk: "#E8FFF8",
    dark: true,
  },
};

const PI = Math.PI;
const f = (n) => n.toFixed(2);
const rad = (a, r, c) => [f(c + Math.cos(a) * r), f(c + Math.sin(a) * r)];

/** The ornamental ring around the counter (300×300 viewBox). */
function ringSvg(o) {
  const c = 150;
  const s = [];
  if (o.ring === "star") {
    for (let k = 0; k < 16; k++) {
      const a = (k / 16) * 2 * PI;
      const [x, y] = rad(a, 128, c);
      s.push(
        `<ellipse cx="${x}" cy="${y}" rx="15" ry="9" transform="rotate(${f((a * 180) / PI)} ${x} ${y})" fill="${o.o2}" stroke="${o.o1}" stroke-width="1.5"/>`,
      );
    }
    for (let q = 0; q < 2; q++)
      s.push(
        `<rect x="58" y="58" width="184" height="184" rx="10" fill="none" stroke="${o.o1}" stroke-width="2" transform="rotate(${q * 45} ${c} ${c})"/>`,
      );
    s.push(`<circle cx="${c}" cy="${c}" r="110" fill="none" stroke="${o.o1}" stroke-width="1.2" stroke-dasharray="2 5"/>`);
    for (let k = 0; k < 32; k++) {
      const [x, y] = rad((k / 32) * 2 * PI, 146, c);
      s.push(`<circle cx="${x}" cy="${y}" r="2.6" fill="${o.o1}"/>`);
    }
  } else if (o.ring === "floral") {
    s.push(`<circle cx="${c}" cy="${c}" r="118" fill="none" stroke="${o.o3}" stroke-width="2"/>`);
    s.push(`<circle cx="${c}" cy="${c}" r="126" fill="none" stroke="${o.o3}" stroke-width="1" opacity=".6"/>`);
    for (let k = 0; k < 28; k++) {
      const a = (k / 28) * 2 * PI;
      const [x, y] = rad(a, 122 + (k % 2 ? 12 : -12), c);
      const rot = (a * 180) / PI + (k % 2 ? 40 : -40);
      s.push(`<path d="M0 0 C6 -9 16 -9 22 0 C16 9 6 9 0 0Z" fill="${o.o3}" transform="translate(${x} ${y}) rotate(${f(rot)})"/>`);
    }
    for (let k = 0; k < 7; k++) {
      const [x, y] = rad((k / 7) * 2 * PI + 0.2, 124, c);
      for (let p = 0; p < 5; p++)
        s.push(
          `<ellipse cx="0" cy="-8" rx="6" ry="9" fill="${o.o2}" stroke="${o.o1}" stroke-width=".8" transform="translate(${x} ${y}) rotate(${p * 72 + k * 10})"/>`,
        );
      s.push(`<circle cx="${x}" cy="${y}" r="3.5" fill="${o.o4}"/>`);
    }
  } else if (o.ring === "lace") {
    for (let k = 0; k < 24; k++) {
      const a = (k / 24) * 2 * PI;
      const [x, y] = rad(a, 132, c);
      const [x2, y2] = rad(a, 118, c);
      const rot = (a * 180) / PI + 90;
      s.push(`<path d="M-14 0 A14 14 0 0 1 14 0" fill="none" stroke="${o.o1}" stroke-width="1.6" transform="translate(${x} ${y}) rotate(${f(rot)})"/>`);
      s.push(`<path d="M0 6 L-5 -6 L0 -11 L5 -6Z" fill="${o.o2}" transform="translate(${x2} ${y2}) rotate(${f(rot - 180)})"/>`);
    }
    for (const r of [106, 142])
      for (let k = 0; k < 48; k++) {
        const [x, y] = rad((k / 48) * 2 * PI, r, c);
        s.push(`<circle cx="${x}" cy="${y}" r="1.7" fill="${o.o1}"/>`);
      }
  } else if (o.ring === "rosette") {
    for (let k = 0; k < 12; k++) {
      const t = `translate(${c} ${c}) rotate(${k * 30})`;
      const t2 = `translate(${c} ${c}) rotate(${k * 30 + 15})`;
      s.push(`<path d="M0 -150 C14 -132 16 -116 0 -100 C-16 -116 -14 -132 0 -150Z" fill="${k % 2 ? o.o2 : o.o3}" stroke="${o.o1}" stroke-width="1.2" transform="${t}"/>`);
      s.push(`<path d="M0 -138 C6 -126 6 -118 0 -110 C-6 -118 -6 -126 0 -138Z" fill="${o.o4}" transform="${t}"/>`);
      s.push(`<circle cx="0" cy="-118" r="4" fill="${o.o1}" transform="${t2}"/>`);
      s.push(`<path d="M0 -112 L7 -100 L0 -94 L-7 -100Z" fill="${o.o4}" transform="${t2}"/>`);
    }
    s.push(`<circle cx="${c}" cy="${c}" r="100" fill="none" stroke="${o.o1}" stroke-width="2"/>`);
  } else {
    for (let k = 0; k < 18; k++) {
      const [x, y] = rad((k / 18) * 2 * PI, 120, c);
      const [x2, y2] = rad(((k + 0.5) / 18) * 2 * PI, 146, c);
      s.push(`<circle cx="${x}" cy="${y}" r="20" fill="none" stroke="${o.o1}" stroke-width="1.4"/>`);
      s.push(`<circle cx="${x2}" cy="${y2}" r="3.2" fill="none" stroke="${o.o1}" stroke-width="1.2"/>`);
    }
    s.push(`<circle cx="${c}" cy="${c}" r="102" fill="none" stroke="${o.o1}" stroke-width="1" stroke-dasharray="1 4"/>`);
  }
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 300">${s.join("")}</svg>`;
}

/** One tile of the repeating background pattern. */
function patternSvg(kind, col, opacity) {
  const s = [];
  let w = 80;
  if (kind === "girih") {
    w = 90;
    for (let q = 0; q < 2; q++)
      s.push(`<rect x="23" y="23" width="44" height="44" transform="rotate(${q * 45} 45 45)" fill="none" stroke="${col}" stroke-width="1.2"/>`);
    s.push(`<circle cx="45" cy="45" r="9" fill="none" stroke="${col}"/>`);
    for (const [x, y] of [[0, 0], [90, 0], [0, 90], [90, 90]]) s.push(`<circle cx="${x}" cy="${y}" r="6" fill="none" stroke="${col}"/>`);
    s.push(`<path d="M0 45 H14 M76 45 H90 M45 0 V14 M45 76 V90" stroke="${col}"/>`);
  } else if (kind === "petals") {
    w = 110;
    for (const [x, y, r] of [[10, 20, 30], [60, 70, -40], [85, 15, 110]])
      s.push(`<path d="M0 0 C8 -13 22 -13 30 0 C22 13 8 13 0 0Z" fill="${col}" transform="translate(${x} ${y}) rotate(${r})"/>`);
    for (let p = 0; p < 5; p++) s.push(`<ellipse cx="0" cy="-7" rx="5" ry="8" fill="${col}" transform="translate(40 40) rotate(${p * 72})"/>`);
  } else if (kind === "damask") {
    w = 70;
    s.push(
      `<path d="M35 6 C46 18 46 28 35 35 C24 28 24 18 35 6Z M35 64 C46 52 46 42 35 35 C24 42 24 52 35 64Z M6 35 C18 24 28 24 35 35 C28 46 18 46 6 35Z M64 35 C52 24 42 24 35 35 C42 46 52 46 64 35Z" fill="none" stroke="${col}" stroke-width="1.2"/>`,
    );
    for (const [x, y] of [[0, 0], [70, 0], [0, 70], [70, 70]]) s.push(`<circle cx="${x}" cy="${y}" r="4" fill="${col}"/>`);
  } else if (kind === "arabesque") {
    w = 96;
    for (let k = 0; k < 8; k++)
      s.push(`<path d="M0 -30 C10 -20 10 -10 0 -4 C-10 -10 -10 -20 0 -30Z" fill="none" stroke="${col}" stroke-width="1.1" transform="translate(48 48) rotate(${k * 45})"/>`);
    s.push(`<circle cx="48" cy="48" r="34" fill="none" stroke="${col}" stroke-width=".8"/>`);
    for (const [x, y] of [[0, 0], [96, 0], [0, 96], [96, 96]]) s.push(`<circle cx="${x}" cy="${y}" r="10" fill="none" stroke="${col}"/>`);
  } else {
    w = 60;
    s.push(`<path d="M0 30 C15 15 15 15 30 30 C45 45 45 45 60 30" fill="none" stroke="${col}" stroke-width="1.3"/>`);
    s.push(`<circle cx="30" cy="30" r="10" fill="none" stroke="${col}"/><circle cx="0" cy="0" r="2.5" fill="${col}"/><circle cx="60" cy="60" r="2.5" fill="${col}"/>`);
  }
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${w}" opacity="${opacity}">${s.join("")}</svg>`;
}

/** The card's corner flourish, drawn for the top-right corner; [flip] mirrors it for the others. */
function cornerSvg(o, sx, sy) {
  const line = o.dark ? o.o1 : o.accent;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 60" width="40" height="40"><g transform="translate(${sx === 1 ? 60 : 0} ${sy === 1 ? 0 : 60}) scale(${-sx} ${sy})"><path d="M4 56 V22 C4 12 12 4 22 4 H56" fill="none" stroke="${line}" stroke-width="2"/><path d="M12 56 V26 C12 18 18 12 26 12 H56" fill="none" stroke="${line}" stroke-width="1" opacity=".6"/><path d="M14 14 l7 -7 l7 7 l-7 7z" fill="${o.o2}" stroke="${line}"/></g></svg>`;
}


const out = {};
for (const [id, o] of Object.entries(ORNAMENTS)) {
  out[id] = {
    colors: o,
    ring: ringSvg(o),
    pattern: patternSvg(o.pattern, o.pat, o.patOpacity),
    panelPattern: patternSvg(o.pattern, o.o1, 0.18),
    corners: [cornerSvg(o, 1, 1), cornerSvg(o, -1, 1), cornerSvg(o, 1, -1), cornerSvg(o, -1, -1)],
  };
}
writeFileSync(new URL("../../apps/web/src/lib/adhkar-ornaments.json", import.meta.url), JSON.stringify(out, null, 1) + "\n");
