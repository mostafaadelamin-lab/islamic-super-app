/**
 * Strings and styles of «دعاء الركوب» and «رخص المسافر» on the website (owner 2026-11-29), kept with these
 * parts instead of web.*.json / globals.css so a change here only touches them (owner rule: upload changed
 * files only). The religious texts are not here: they come from travel.v1.json and rukhas.v1.json.
 */
import type { Locale } from "@/lib/i18n";

const STRINGS = {
  duaCard: { ar: "دعاء الركوب والسفر", en: "Riding and travel duas" },
  listen: { ar: "استمع", en: "Listen" },
  hisn: { ar: "حصن المسلم", en: "Hisn al-Muslim" },
  arabicOnly: { ar: "", en: "The duas are in Arabic." },
  alertTitle: { ar: "تنبيه رخص المسافر", en: "Traveller's notice" },
  alertBody: {
    ar: "إذا فتحت الموقع وأنت بعيد عن مدينتك نحو {km} كم أو أكثر، يظهر لك شريط «يبدو أنك مسافر» بالأعلى، مرة واحدة في كل سفرة.",
    en: "If you open the site about {km} km or more from your home city, a «You seem to be travelling» bar shows at the top, once per trip.",
  },
  alertOn: { ar: "تفعيل التنبيه", en: "Turn on" },
  alertOff: { ar: "إيقاف التنبيه", en: "Turn off" },
  alertHint: {
    ar: "يطلب إذن الموقع من المتصفح · يُحسب على جهازك فقط ولا يُرسل لأي جهة",
    en: "Asks the browser for your location · worked out on your device only, never sent anywhere",
  },
  alertLimit: {
    ar: "يعمل والموقع مفتوح فقط. التنبيه في الخلفية متاح في تطبيق «رتّل وصلِّ».",
    en: "Works only while the site is open. The background notice is in the Rattil wa Salli app.",
  },
  denied: {
    ar: "لم يسمح المتصفح بالموقع. اسمح به من إعدادات الموقع في المتصفح ثم أعد المحاولة.",
    en: "The browser did not allow location. Allow it in the site settings of your browser, then try again.",
  },
  home: { ar: "مدينتي الأساسية", en: "My home city" },
  homeHere: { ar: "اجعل مكاني الحالي مدينتي", en: "Make where I am my home" },
  myPlace: { ar: "مكاني", en: "My place" },
  now: { ar: "أنت الآن على بُعد نحو {km} كم من {city}.", en: "You are about {km} km from {city}." },
  bannerTitle: { ar: "يبدو أنك مسافر", en: "You seem to be travelling" },
  bannerBody: {
    ar: "أنت على بُعد نحو {km} كم من {city}. اقرأ رخص المسافر في القصر والجمع: الحديث وشرحه من فتاوى ابن باز.",
    en: "You are about {km} km from {city}. Read the traveller's concessions on shortening and joining prayers: the hadith and Ibn Baz's fatwas.",
  },
  bannerOpen: { ar: "اقرأ الرخص", en: "Read the concessions" },
  close: { ar: "إغلاق", en: "Close" },
  // «هل أنت مسافر؟» (owner 2026-11-30)
  askTitle: { ar: "«هل أنت مسافر؟» في المطار والموقف والميناء", en: "«Are you travelling?» at airports, stations and ports" },
  askBody: {
    ar: "إذا فتحت الموقع وأنت في مطار أو موقف سفر (أتوبيسات أو ميكروباصات بين المحافظات) أو ميناء، يسألك «هل أنت مسافر؟». «نعم» يشغّل دعاء السفر ويعرض نصه، و«لا» لا يحدث شيء.",
    en: "If you open the site at an airport, an intercity bus or microbus station, or a port, it asks «Are you travelling?». Yes plays the travel dua and shows its text; No does nothing.",
  },
  askOn: { ar: "تفعيل", en: "Turn on" },
  askOff: { ar: "إيقاف", en: "Turn off" },
  askHint: {
    ar: "يحتاج الموقع الدقيق للمواقف والموانئ · يُحسب على جهازك فقط",
    en: "Stations and ports need the precise location · worked out on your device only",
  },
  askQ: { ar: "هل أنت مسافر؟", en: "Are you travelling?" },
  askHere: {
    ar: "يبدو أنك في {place}. «نعم» يشغّل دعاء السفر.",
    en: "You seem to be at {place}. Yes plays the travel dua.",
  },
  placeA: { ar: "المطار", en: "the airport" },
  placeB: { ar: "موقف سفر", en: "a travel station" },
  placeP: { ar: "الميناء", en: "the port" },
  yes: { ar: "نعم", en: "Yes" },
  no: { ar: "لا", en: "No" },
  stop: { ar: "إيقاف", en: "Stop" },
  travelDua: { ar: "دعاء السفر", en: "The travel dua" },
  // «رخص المسافر» page
  title: { ar: "رخص المسافر", en: "The traveller's concessions" },
  intro: {
    ar: "إذا سافرت مسافة نحو {km} كم فأكثر عن بلدك، شُرع لك قصر الصلاة الرباعية وجمعها، كما في فتوى سماحة الشيخ ابن باز رحمه الله أدناه.",
    en: "When you travel about {km} km or more from your town, you may shorten the four-unit prayers and join them, as in Sheikh Ibn Baz's fatwa below.",
  },
  hadith: { ar: "الحديث", en: "The hadith" },
  explain: { ar: "الشرح من فتاوى ابن باز", en: "Explanation: Ibn Baz's fatwas" },
  topics: { ar: "رخص السفر", en: "Travel concessions" },
  duas: { ar: "أدعية السفر", en: "Travel duas" },
  source: { ar: "المصدر", en: "Source" },
  entry: { ar: "رخص المسافر", en: "The traveller's concessions" },
  entrySub: {
    ar: "الحديث وفتاوى ابن باز في القصر والجمع، وأدعية السفر",
    en: "The hadith, Ibn Baz's fatwas on shortening and joining, and the travel duas",
  },
} as const;

export type TravelString = keyof typeof STRINGS;

export function ts(locale: Locale, key: TravelString, vars: Record<string, string> = {}): string {
  const s: string = STRINGS[key][locale === "ar" ? "ar" : "en"];
  return s.replace(/\{(\w+)\}/g, (m, k: string) => vars[k] ?? m);
}

export const TRAVEL_CSS = `
.tv-tabs { display: flex; gap: 6px; flex-wrap: wrap; margin: var(--space-sm) 0; }
.tv-dua { font-family: var(--font-quran, inherit); font-size: 1.2rem; line-height: 2.1; margin: var(--space-sm) 0; }
.tv-src { display: block; margin-bottom: var(--space-sm); }
.tv-audio audio { width: 100%; max-width: 420px; }
.tv-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: var(--space-md); margin: var(--space-md) 0; }
.tv-row { display: flex; gap: var(--space-sm); align-items: center; flex-wrap: wrap; }
.tv-banner {
  display: flex;
  gap: var(--space-md);
  align-items: center;
  margin: var(--space-sm) auto;
  max-width: 1180px;
  padding: 12px 18px;
  border-radius: 16px;
  color: #fff;
  background: linear-gradient(135deg, var(--color-primary), color-mix(in srgb, var(--color-primary) 70%, #fff));
}
.tv-banner > div { flex: 1; }
.tv-banner strong { display: block; font-size: 1.05rem; }
.tv-banner p { margin: 2px 0 0; opacity: 0.92; }
.tv-banner .btn { background: #fff; color: var(--color-primary); }
.tv-banner .tv-x { background: transparent; border: 0; color: #fff; cursor: pointer; padding: 4px; }
.tv-banner .tv-ask-dua { font-family: var(--font-quran, inherit); font-size: 1.05rem; line-height: 2; opacity: 1; }
.tv-banner .tv-ask-btns { display: flex; gap: 8px; }
.tv-hadith { font-size: 1.15rem; line-height: 2; }
.tv-hero { display: flex; gap: var(--space-md); align-items: center; }
@media (max-width: 640px) {
  .tv-banner { margin: var(--space-sm) 16px; flex-wrap: wrap; }
}
`;
