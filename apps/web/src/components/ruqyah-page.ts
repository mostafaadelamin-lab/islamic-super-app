/**
 * Strings and styles of the «الرقية الشرعية» section pages (owner 2026-11-29), kept with the pages instead of
 * web.*.json / globals.css so a change here only touches these pages (owner rule: upload changed files only).
 */
import type { Locale } from "@/lib/i18n";

const STRINGS = {
  evidence: { ar: "دليل الرقية بالقرآن والسنة", en: "Ruqyah in the Quran and the Sunnah" },
  mainSub: { ar: "مقروءة ومسموعة بصوت الشيخ خالد الحبشي", en: "To read and to hear, recited by Sheikh Khalid al-Habashi" },
  read: { ar: "اقرأ", en: "Read" },
  listen: { ar: "استمع", en: "Listen" },
  types: { ar: "أنواع الرقية", en: "Kinds of ruqyah" },
  allTypes: { ar: "كل الأنواع", en: "All kinds" },
  allTypesSub: { ar: "{n} نوعًا مسموعًا", en: "{n} recordings" },
  books: { ar: "من كتب أهل العلم", en: "From the scholars' books" },
  kids: { ar: "رقية الأطفال", en: "Ruqyah for children" },
  textToo: { ar: "مقروءة", en: "With text" },
  textOnly: { ar: "مقروءة فقط", en: "Text only" },
  minutes: { ar: "{n} دقيقة", en: "{n} min" },
  hours: { ar: "{h} ساعة و{m} دقيقة", en: "{h} h {m} min" },
  ibnBazSub: { ar: "آيات وأدعية من السنة · مقروءة ومسموعة", en: "Verses and Sunnah duas · read and listen" },
  jamiaSub: { ar: "آيات و١١ دعاءً من السنة · بعدّاد", en: "Verses and 11 Sunnah duas · with a counter" },
  sihrSub: { ar: "خطوة بخطوة من فتوى سماحة الشيخ ابن باز", en: "Step by step, from Sheikh Ibn Baz's fatwa" },
  kidsShortSub: { ar: "ما كان النبي ﷺ يعوّذ به الحسن والحسين والمعوذات", en: "The Prophet's ﷺ words for al-Hasan and al-Husayn" },
  kidsFullSub: { ar: "الفاتحة وآية الكرسي وخواتيم البقرة والمعوذات ورقية جبريل", en: "Al-Fatiha, Ayat al-Kursi, al-Baqarah's end, the Mu'awwidhat" },
  back: { ar: "الرقية الشرعية", en: "Ruqyah" },
  habashiPage: { ar: "اختيار الآيات وتلاوتها: الشيخ خالد بن إبراهيم الحبشي.", en: "Verses chosen and recited by Sheikh Khalid bin Ibrahim al-Habashi." },
  habashiText: {
    ar: "الآيات من نص مصحف المدينة، والأدعية كما يقرؤها الشيخ؛ وما لم نجد له حديثًا كُتب بجانبه «من دعاء الشيخ».",
    en: "The verses are the Madinah Mushaf text; the duas are as the sheikh reads them.",
  },
  audioOnly: { ar: "هذا النوع مسموع فقط.", en: "This kind is audio only." },
  madeAudio: {
    ar: "التسجيل: الآيات بصوت الشيخ مشاري العفاسي، والأدعية من تسجيلات حصن المسلم.",
    en: "Recording: the verses by Sheikh Mishary Alafasy, the duas from the Hisn al-Muslim recordings.",
  },
  source: { ar: "المصدر: {src}", en: "Source: {src}" },
  readable: { ar: "الأنواع المقروءة", en: "Kinds with text" },
} as const;

export type RuqyahString = keyof typeof STRINGS;

export function qs(locale: Locale, key: RuqyahString, vars: Record<string, string> = {}): string {
  const s: string = STRINGS[key][locale === "ar" ? "ar" : "en"];
  return s.replace(/\{(\w+)\}/g, (m, k: string) => vars[k] ?? m);
}

export const RUQYAH_CSS = `
.rq-evidence .quran { margin: 0 0 var(--space-xs); text-align: center; }
.rq-evidence p.hadith { margin: 0; text-align: center; font-weight: 600; }
.rq-main { display: grid; grid-template-columns: 1fr 1fr; gap: var(--space-md); margin: var(--space-md) 0; }
.rq-main a {
  display: flex; flex-direction: column; gap: 6px; min-height: 150px; padding: var(--space-md);
  border-radius: 20px; color: var(--hero-ink); text-decoration: none; background: var(--hero-bg);
  box-shadow: var(--shadow-md);
}
.rq-main a:nth-child(2) { background: linear-gradient(150deg, var(--primary-deep) 0%, var(--color-primary) 100%); }
.rq-main strong { font-size: 1.2rem; }
.rq-main .rq-tags { margin-top: auto; display: flex; gap: 6px; flex-wrap: wrap; }
.rq-main .rq-tags span {
  display: inline-flex; gap: 4px; align-items: center; border-radius: 14px; padding: 2px 10px; font-size: 0.82rem;
  background: rgb(255 255 255 / 18%);
}
.rq-types { display: grid; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); gap: var(--space-sm); }
.rq-types a {
  display: flex; flex-direction: column; align-items: center; gap: 4px; padding: var(--space-sm); text-align: center;
  border: 1px solid var(--color-line); border-radius: 14px; background: var(--color-surface); color: inherit;
  text-decoration: none; font-weight: 600; min-height: 84px; justify-content: center;
}
.rq-types a:hover { border-color: var(--color-primary); }
.rq-types a .icon { color: var(--color-primary); }
.rq-types a small { font-weight: 400; color: var(--color-muted); }
.rq-types a.rq-all { background: color-mix(in srgb, var(--color-primary) 12%, var(--color-surface)); color: var(--color-primary); }
.rq-list { display: grid; gap: 8px; margin: 0; padding: 0; list-style: none; }
.rq-list a {
  display: flex; gap: var(--space-sm); align-items: center; padding: 10px 12px; border: 1px solid var(--color-line);
  border-radius: 14px; background: var(--color-surface); color: inherit; text-decoration: none;
}
.rq-list a:hover { border-color: var(--color-primary); }
.rq-list a .icon { color: var(--color-primary); flex: 0 0 auto; }
.rq-list a span { display: flex; flex-direction: column; min-width: 0; }
.rq-chips { display: flex; gap: 6px; flex-wrap: wrap; margin-bottom: var(--space-sm); }
.rq-chips a.chip { text-decoration: none; }
.ruqyah-how { line-height: 2; margin: var(--space-sm) 0; padding: var(--space-sm) var(--space-md);
  border-inline-start: 3px solid var(--color-accent, var(--color-primary)); background: var(--color-surface); border-radius: 10px; }
@media (max-width: 520px) { .rq-main { grid-template-columns: 1fr; } }
`;

/** «٢٣ دقيقة» / «ساعة و٧ دقيقة». */
export function rqDuration(locale: Locale, sec: number, digits: (n: number) => string): string {
  const m = Math.max(1, Math.round(sec / 60));
  if (m < 60) return qs(locale, "minutes", { n: digits(m) });
  return qs(locale, "hours", { h: digits(Math.floor(m / 60)), m: digits(m % 60) });
}
