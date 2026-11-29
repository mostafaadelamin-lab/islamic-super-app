/**
 * Ornamented adhkar themes (owner 2026-11-29 approved all five mockups). The owner's screenshots of another app
 * were a mood reference only: every pattern, ring and corner is our own art. The SVG art is data, written by
 * tools/adhkar_ornaments/build.mjs; the app draws the same shapes in apps/mobile/lib/ui/adhkar_ornaments.dart.
 *
 * Web rule (keep uploads small): the CSS lives in this page-local string, not in globals.css.
 */
import ART from "./adhkar-ornaments.json";

interface OrnamentColors {
  readonly bgTop: string;
  readonly bgBottom: string;
  readonly ink: string;
  readonly muted: string;
  readonly card: string;
  readonly cardBorder: string;
  readonly panelTop: string;
  readonly panelBottom: string;
  readonly panelInk: string;
  readonly o2: string;
  readonly accent: string;
  readonly button: string;
  readonly buttonInk: string;
  readonly tool: string;
  readonly toolInk: string;
  readonly dark: boolean;
}

interface OrnamentArt {
  readonly colors: OrnamentColors;
  readonly ring: string;
  readonly pattern: string;
  readonly panelPattern: string;
  readonly corners: readonly [string, string, string, string];
}

export const ORNAMENT_IDS = ["gold", "blossom", "coral", "indigo", "teal"] as const;
export type OrnamentId = (typeof ORNAMENT_IDS)[number];

const art = ART as unknown as Readonly<Record<OrnamentId, OrnamentArt>>;

/** Names shown in «إعدادات الأذكار» (page-local, not in the shared i18n files). */
export const ORNAMENT_NAMES: Readonly<Record<OrnamentId, { readonly ar: string; readonly en: string }>> = {
  gold: { ar: "ذهبي رملي", en: "Golden sand" },
  blossom: { ar: "لافندر وزهور", en: "Lavender blossom" },
  coral: { ar: "مرجاني ناعم", en: "Soft coral" },
  indigo: { ar: "كحلي مزخرف", en: "Ornate navy" },
  teal: { ar: "فيروزي هادئ", en: "Calm teal" },
};
export const ORNAMENT_GROUPS = {
  ornamented: { ar: "مزخرفة", en: "Ornamented" },
  plain: { ar: "ألوان سادة", en: "Plain colours" },
} as const;

export function isOrnament(id: string): id is OrnamentId {
  return (ORNAMENT_IDS as readonly string[]).includes(id);
}

/** An SVG as a CSS url(): quotes and brackets escaped too, so it is safe inside any CSS value. */
export function svgUrl(svg: string): string {
  const data = encodeURIComponent(svg).replaceAll("'", "%27").replaceAll("(", "%28").replaceAll(")", "%29");
  return `url("data:image/svg+xml,${data}")`;
}

const CORNER_PLACES = [
  "top 6px right 6px",
  "top 6px left 6px",
  "bottom 6px right 6px",
  "bottom 6px left 6px",
] as const;

function themeCss(id: OrnamentId): string {
  const { colors: o, ring, pattern, panelPattern, corners } = art[id];
  const sel = `.adhkar-look.bg-${id}`;
  const page = `${svgUrl(pattern)}, linear-gradient(180deg, ${o.bgTop}, ${o.bgBottom})`;
  const ringUrl = svgUrl(ring);
  const cornerBg = corners.map((c, i) => `${svgUrl(c)} ${CORNER_PLACES[i]} / 40px no-repeat`).join(", ");
  const onAccent = o.dark ? o.buttonInk : o.card;
  return `${sel} {
  --look-bg: ${page};
  --color-ink: ${o.ink};
  --color-muted: ${o.muted};
  --color-surface: ${o.card};
  --color-surface-2: ${o.tool};
  --color-line: ${o.cardBorder};
  --color-primary: ${o.accent};
  --color-accent: ${o.accent};
  --color-on-primary: ${onAccent};
}
${sel} .tool-tile { background: ${o.tool}; color: ${o.toolInk}; }
${sel} .dhikr {
  background: ${cornerBg}, ${o.card};
  border: 1.5px solid ${o.cardBorder};
  padding: calc(var(--space-lg) + 10px) calc(var(--space-lg) + 12px);
  box-shadow: 0 6px 16px rgb(0 0 0 / 10%);
}
${sel} .dhikr.done { background: ${cornerBg}, color-mix(in srgb, ${o.card} 85%, ${o.bgBottom}); }
${sel} .dhikr-foot {
  position: relative;
  flex-direction: column;
  justify-content: center;
  min-height: 250px;
  margin-top: var(--space-sm);
  border-radius: 20px;
  color: ${o.panelInk};
  background: ${ringUrl} center / 240px 240px no-repeat, ${svgUrl(panelPattern)},
    linear-gradient(180deg, ${o.panelTop}, ${o.panelBottom});
}
${sel} .dhikr-foot > .muted {
  position: absolute;
  top: 10px;
  inset-inline-start: 14px;
  color: ${o.panelInk};
}
${sel} .counter {
  width: 132px;
  height: 132px;
  min-width: 0;
  padding: 0;
  border-radius: 50%;
  flex-direction: column;
  background: ${o.button};
  color: ${o.buttonInk};
  font-size: 30px;
  box-shadow: 0 0 0 5px ${o.o2}, 0 8px 18px rgb(0 0 0 / 25%);
}
${sel} .counter.done { background: ${o.accent}; color: ${onAccent}; }
.swatch.bg-${id} { background: ${ringUrl} center / 80% no-repeat, ${page}; }`;
}

/**
 * Owner 2026-11-29 (live-site screenshots): the counter panel was a wide empty band on a computer, the five
 * ornament pictures wrapped 4 + 1, and the settings sheet had no «تم» at the bottom. So: the panel is a
 * centred medallion (smaller in «قائمة»), the five pictures share one row, and the sheet ends in a «تم» bar
 * that stays in view; on a computer the sheet sits in the middle of the screen.
 */
const ORN = (rest: string): string => ORNAMENT_IDS.map((id) => `.adhkar-look.bg-${id} ${rest}`).join(", ");
const LAYOUT_CSS = `${ORN(".dhikr-foot")} { width: 100%; max-width: 440px; margin-inline: auto; }
${ORN(".dhikr-list.compact .dhikr-foot")} { max-width: 360px; min-height: 190px; background-size: 180px 180px, auto, auto; }
${ORN(".dhikr-list.compact .counter")} { width: 100px; height: 100px; font-size: 24px; }
.bg-picks.orn { grid-template-columns: repeat(5, minmax(0, 1fr)); }
.bg-picks.orn .small { font-size: 12px; line-height: 1.3; text-align: center; }
.adhkar-settings { padding-bottom: 0; }
.adhkar-settings .sheet-done {
  position: sticky;
  bottom: 0;
  margin: var(--space-md) calc(-1 * var(--space-lg)) 0;
  padding: var(--space-sm) var(--space-lg) var(--space-md);
  background: var(--color-surface);
  border-top: 1px solid var(--color-line);
}
.adhkar-settings .sheet-done .btn { width: 100%; justify-content: center; }
@media (min-width: 700px) {
  .sheet-backdrop:has(> .adhkar-settings) { align-items: center; padding: var(--space-md); }
  .adhkar-settings { border-radius: 22px; max-height: min(86dvh, 820px); }
}`;

/** All the ornamented themes' CSS (scoped to .adhkar-look.bg-<id> and .swatch.bg-<id>), for one <style>. */
export const ORNAMENT_CSS: string = [...ORNAMENT_IDS.map(themeCss), LAYOUT_CSS].join("\n");
