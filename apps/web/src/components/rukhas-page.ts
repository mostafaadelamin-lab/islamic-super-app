/**
 * Strings and styles of the «الرُّخَص الشرعية» pages (owner 2026-11-29), kept with the pages instead of
 * web.*.json / globals.css so a change here only touches these pages (owner rule: upload changed files only).
 * Only the section name and its one-line description (used by the menus) live in web.*.json.
 */
import type { Locale } from "@/lib/i18n";

const STRINGS = {
  introTitle: { ar: "ما هي الرخصة؟", en: "What is a concession?" },
  introBody: {
    ar: "فتاوى سماحة الشيخ ابن باز رحمه الله في الأخذ بالرخص، منقولة بنصها من موقعه الرسمي.",
    en: "Fatwas of Sheikh Ibn Baz on taking concessions, quoted word for word from his official website.",
  },
  introOpen: { ar: "اقرأ المقدمة", en: "Read the introduction" },
  topicsCount: { ar: "{n} موضوعات", en: "{n} topics" },
  fatwasCount: { ar: "{n} فتاوى", en: "{n} fatwas" },
  recent: { ar: "آخر ما قرأت", en: "Read last" },
  verbatim: {
    ar: "نصوص الفتاوى منقولة حرفيًّا من الموقع الرسمي لسماحة الشيخ عبد العزيز بن باز رحمه الله (binbaz.org.sa).",
    en: "The fatwas are quoted word for word from the official website of Sheikh Abdulaziz Ibn Baz (binbaz.org.sa).",
  },
  next: { ar: "التالي: {title}", en: "Next: {title}" },
  question: { ar: "السؤال", en: "Question" },
  answer: { ar: "الجواب", en: "Answer" },
  listen: { ar: "استمع للفتوى بصوت الشيخ", en: "Listen to the fatwa in the sheikh's voice" },
  sourceName: { ar: "فتاوى ابن باز", en: "Ibn Baz fatwas" },
  source: { ar: "المصدر", en: "Source" },
  share: { ar: "مشاركة", en: "Share" },
  copied: { ar: "نُسخ نص الفتوى، الصقه حيث تشاء.", en: "The fatwa was copied; paste it wherever you like." },
  topics: { ar: "موضوعات القسم", en: "Topics in this section" },
  arabicOnly: { ar: "", en: "The fatwas are in Arabic only." },
} as const;

export type RukhasString = keyof typeof STRINGS;

export function rs(locale: Locale, key: RukhasString, vars: Record<string, string> = {}): string {
  const s: string = STRINGS[key][locale === "ar" ? "ar" : "en"];
  return s.replace(/\{(\w+)\}/g, (m, k: string) => vars[k] ?? m);
}

export const RUKHAS_CSS = `
.rk-intro {
  display: flex;
  gap: var(--space-md);
  align-items: center;
  text-decoration: none;
  color: inherit;
  margin-bottom: var(--space-md);
}
.rk-intro p { margin: 4px 0 0; }
.rk-badge {
  flex: 0 0 auto;
  display: inline-grid;
  place-items: center;
  width: 48px;
  height: 48px;
  border-radius: 14px;
  background: color-mix(in srgb, var(--color-primary) 12%, transparent);
  color: var(--color-primary);
}
.rk-sections {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: var(--space-md);
  margin-bottom: var(--space-md);
}
.rk-section-head {
  display: flex;
  gap: var(--space-sm);
  align-items: center;
  margin-bottom: var(--space-sm);
}
.rk-section-head h2 { margin: 0; font-size: 1.15rem; }
.rk-topics { list-style: none; margin: 0; padding: 0; display: grid; gap: 6px; }
.rk-topic {
  display: flex;
  gap: var(--space-sm);
  align-items: center;
  padding: 8px 10px;
  border: 1px solid var(--color-line);
  border-radius: 12px;
  text-decoration: none;
  color: inherit;
  background: var(--color-surface);
}
.rk-topic:hover, .rk-topic[aria-current="page"] { border-color: var(--color-primary); }
.rk-topic[aria-current="page"] { background: color-mix(in srgb, var(--color-primary) 10%, var(--color-surface)); }
.rk-topic .icon { color: var(--color-primary); flex: 0 0 auto; }
.rk-topic span { display: flex; flex-direction: column; min-width: 0; }
.rk-layout { display: grid; grid-template-columns: minmax(0, 1fr); gap: var(--space-md); }
.rk-layout > * { min-width: 0; }
/* Phones: the section's topics are one row that scrolls sideways, so the fatwas start near the top. */
@media (max-width: 899px) {
  .rk-aside .rk-topics { display: flex; overflow-x: auto; gap: 6px; padding-bottom: 4px; scrollbar-width: thin; }
  .rk-aside .rk-topics li { flex: 0 0 auto; }
  .rk-aside .rk-topic { padding: 6px 10px; }
  .rk-aside .rk-topic .muted { display: none; }
  .rk-chips { flex-wrap: nowrap; overflow-x: auto; }
  .rk-chips a.chip { flex: 0 0 auto; }
}
@media (min-width: 900px) {
  .rk-layout { grid-template-columns: 280px minmax(0, 1fr); align-items: start; }
  .rk-aside { position: sticky; top: 90px; }
}
.rk-chips { margin-bottom: var(--space-sm); }
.rk-chips a.chip { display: inline-flex; align-items: center; text-decoration: none; }
.rk-fatwa { margin-bottom: var(--space-md); }
.rk-fatwa h2 { font-size: 1.15rem; margin: 0 0 var(--space-sm); color: var(--color-primary); }
.rk-label { font-weight: 700; color: var(--color-secondary, var(--color-primary)); margin: var(--space-sm) 0 4px; }
.rk-text { line-height: 2; margin: 0 0 var(--space-xs); text-align: justify; }
.rk-aaya { color: var(--color-primary); font-weight: 600; }
.rk-hadith { color: var(--color-secondary, var(--color-primary)); font-weight: 600; }
.rk-hon { font-size: 0.82em; }
.rk-audio { margin: var(--space-sm) 0; }
.rk-audio p { margin: 0 0 4px; font-weight: 600; }
.rk-audio audio { width: 100%; }
.rk-notes { font-size: 0.88rem; border-top: 1px solid var(--color-line); padding-top: var(--space-xs); margin-top: var(--space-sm); }
.rk-notes ol { margin: 0; padding-inline-start: 1.4em; }
.rk-foot { display: flex; flex-wrap: wrap; gap: var(--space-xs); align-items: center; margin-top: var(--space-sm); }
.rk-foot .muted { flex: 1; }
.rk-next { display: flex; justify-content: flex-end; margin: var(--space-md) 0; }
`;
