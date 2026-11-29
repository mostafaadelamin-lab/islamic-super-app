import type { IconName } from "@/components/Icon";
import { SECTIONS, type Section } from "@/components/SectionTiles";
import { href } from "@/lib/locale-path";
import { withBase } from "@/lib/base-path";
import type { Locale } from "@/lib/i18n";

/**
 * Website navigation (desktop / wide screens): every section of the site grouped into menus, used by the
 * header drop-down menus, the footer site map, the home page and the breadcrumbs. Phones keep the app-style
 * bottom tab bar (MainNav); this is the website-style structure the owner asked for on 2026-11-14.
 */
export interface SiteGroup {
  /** i18n key of the menu / column title */
  title: string;
  /** i18n key of the short description shown in the menu and on the home page */
  sub: string;
  icon: IconName;
  /** first link of the group: where the menu title itself leads */
  path: string;
  /** section paths (from SECTIONS) listed under this menu */
  items: readonly string[];
  /** extra URL segments that belong to this group (for the active state) */
  also?: readonly string[];
}

export const SITE_GROUPS: readonly SiteGroup[] = [
  {
    title: "site.group.quran",
    sub: "site.group.quranSub",
    icon: "quran",
    path: "quran",
    // Every part of the Quran section, incl. the tajweed lessons linked from it (owner 2026-11-29).
    items: ["page/1", "quran", "quran-tajweed", "search", "khatma", "bookmarks", "library"],
    also: ["surah", "page"],
  },
  {
    title: "site.group.prayer",
    sub: "site.group.prayerSub",
    icon: "prayer",
    path: "prayer",
    items: ["prayer", "prayer-month", "prayer-settings", "adhan", "qibla", "mosques", "tracker"],
  },
  {
    title: "site.group.adhkar",
    sub: "site.group.adhkarSub",
    icon: "dua",
    path: "adhkar",
    items: [
      "adhkar-sessions",
      "adhkar-listen",
      "adhkar-daily",
      "adhkar-duas",
      "adhkar-travel",
      "dhikr-reminders",
      "hisn",
      "tasbih",
      "asma",
    ],
    also: ["adhkar"],
  },
  {
    // Its own section (owner 2026-11-29): every kind of ruqyah, read and heard, and every page in the menu.
    title: "ruqyah.title",
    sub: "ruqyah.tileSub",
    icon: "shield",
    path: "ruqyah",
    items: [
      "ruqyah",
      "ruqyah-short",
      "ruqyah-full",
      "ruqyah-types",
      "ruqyah-ibn-baz",
      "ruqyah-jamia",
      "ruqyah-sihr-steps",
      "ruqyah-kids-short",
      "ruqyah-kids-full",
    ],
  },
  {
    title: "site.group.library",
    sub: "site.group.librarySub",
    icon: "book",
    path: "hadith",
    items: [
      "tafsir",
      "hadith",
      "rukhas",
      "lessons",
      "sahaba",
      "sharawi",
      "podcast",
      "stories",
      "nasheeds",
      "reels",
      "zakat",
    ],
  },
  {
    // Its own section, not under the library (owner, 2026-11-20).
    title: "site.group.kids",
    sub: "site.group.kidsSub",
    icon: "kids",
    path: "kids",
    items: [
      "kids-teacher",
      // Owner 2026-11-29: the kids' tajweed lessons are in the menu too, right after the teaching Mushaf.
      "kids-tajweed",
      "kids-prophets",
      "kids-stories",
      "kids-books",
      "kids-heroes",
      "kids-hadith",
      "kids-cards",
      "kids-wudu",
      "kids-salah",
      "kids-islam",
      "kids-iman",
      "kids-ruqyah",
    ],
  },
  {
    // Its own menu (owner, 2026-11-14) and the fifth home card (owner, 2026-11-15): Umrah, then the three
    // kinds of Hajj, then live audio from the Two Holy Mosques.
    title: "site.group.hajj",
    sub: "site.group.hajjSub",
    icon: "kaaba",
    path: "hajj",
    // Owner 2026-11-29: every part of the Hajj page is in its menu (crowd, ihram, the days, Madinah, the guide).
    items: [
      "hajj-umrah",
      "hajj-ifrad",
      "hajj-qiran",
      "hajj-tamattu",
      "hajj-crowd",
      "hajj-live",
      "hajj-ihram",
      "hajj-days",
      "hajj-madinah",
      "hajj-dalil",
    ],
  },
  {
    title: "site.group.about",
    sub: "site.group.aboutSub",
    icon: "info",
    path: "about",
    // The sources page stays linked only from the About page (owner 2026-11-26), so it is not listed here.
    items: ["about", "about-privacy", "help", "help-contact", "settings"],
  },
];

/**
 * Menu entries that are a part of a page rather than a page of their own (owner, 2026-11-14: adhan alerts).
 * `query` adds a search string; `file` is a static page outside the app routes (sources, privacy policy).
 */
interface ExtraItem extends Section {
  page: string;
  hash: string;
  query?: string;
  file?: boolean;
}

const EXTRA: Readonly<Record<string, ExtraItem>> = {
  "ruqyah-short": {
    path: "ruqyah-short",
    page: "ruqyah/short",
    hash: "",
    title: "menu.ruqyahShort",
    sub: "menu.ruqyahShortSub",
    icon: "headphones",
  },
  "ruqyah-full": {
    path: "ruqyah-full",
    page: "ruqyah/full",
    hash: "",
    title: "menu.ruqyahFull",
    sub: "menu.ruqyahFullSub",
    icon: "headphones",
  },
  "ruqyah-types": {
    path: "ruqyah-types",
    page: "ruqyah/types",
    hash: "",
    title: "menu.ruqyahTypes",
    sub: "menu.ruqyahTypesSub",
    icon: "list",
  },
  "ruqyah-ibn-baz": {
    path: "ruqyah-ibn-baz",
    page: "ruqyah/ibn-baz",
    hash: "",
    title: "menu.ruqyahIbnBaz",
    sub: "menu.ruqyahIbnBazSub",
    icon: "openBook",
  },
  "ruqyah-jamia": {
    path: "ruqyah-jamia",
    page: "ruqyah/jamia",
    hash: "",
    title: "menu.ruqyahJamia",
    sub: "menu.ruqyahJamiaSub",
    icon: "dua",
  },
  "ruqyah-sihr-steps": {
    path: "ruqyah-sihr-steps",
    page: "ruqyah/sihr-steps",
    hash: "",
    title: "menu.ruqyahSihrSteps",
    sub: "menu.ruqyahSihrStepsSub",
    icon: "shield",
  },
  "ruqyah-kids-short": {
    path: "ruqyah-kids-short",
    page: "ruqyah/kids-short",
    hash: "",
    title: "menu.ruqyahKidsShort",
    sub: "menu.ruqyahKidsShortSub",
    icon: "kids",
  },
  "ruqyah-kids-full": {
    path: "ruqyah-kids-full",
    page: "ruqyah/kids-full",
    hash: "",
    title: "menu.ruqyahKidsFull",
    sub: "menu.ruqyahKidsFullSub",
    icon: "kids",
  },
  "quran-tajweed": {
    path: "quran-tajweed",
    page: "lessons",
    hash: "",
    query: "topic=tajweed",
    title: "menu.quranTajweed",
    sub: "menu.quranTajweedSub",
    icon: "openBook",
  },
  "prayer-month": {
    path: "prayer-month",
    page: "prayer",
    hash: "month",
    title: "prayer.monthTitle",
    sub: "menu.prayerMonthSub",
    icon: "calendarCheck",
  },
  "prayer-settings": {
    path: "prayer-settings",
    page: "prayer",
    hash: "prayer-settings",
    title: "menu.prayerSettings",
    sub: "menu.prayerSettingsSub",
    icon: "location",
  },
  "adhkar-sessions": {
    path: "adhkar-sessions",
    // A page of its own since 2026-11-29 (owner: only the صباح / مساء adhkar, not the whole hub).
    page: "adhkar/sessions",
    hash: "",
    title: "adhkar.morningEvening",
    sub: "menu.adhkarSessionsSub",
    icon: "dua",
  },
  "adhkar-listen": {
    path: "adhkar-listen",
    page: "adhkar",
    hash: "adhkar-listen",
    title: "adhkar.listenHeader",
    sub: "adhkar.alafasy",
    icon: "headphones",
  },
  "adhkar-daily": {
    path: "adhkar-daily",
    // Inside Hisn al-Muslim since 2026-11-29 (owner: no duplicate cards on the adhkar hub).
    page: "hisn",
    hash: "adhkar-daily",
    title: "adhkar.daily",
    sub: "menu.adhkarDailySub",
    icon: "moon",
  },
  "adhkar-travel": {
    path: "adhkar-travel",
    page: "adhkar",
    hash: "travel",
    title: "menu.adhkarTravel",
    sub: "menu.adhkarTravelSub",
    icon: "car",
  },
  "adhkar-duas": {
    path: "adhkar-duas",
    // Inside Hisn al-Muslim since 2026-11-29 (owner: no duplicate cards on the adhkar hub).
    page: "hisn",
    hash: "adhkar-duas",
    title: "adhkar.duas",
    sub: "menu.adhkarDuasSub",
    icon: "dua",
  },
  "kids-tajweed": {
    path: "kids-tajweed",
    page: "kids",
    hash: "tajweed",
    title: "menu.kidsTajweed",
    sub: "menu.kidsTajweedSub",
    icon: "quran",
  },
  "hajj-ihram": {
    path: "hajj-ihram",
    page: "hajj",
    hash: "ihram",
    title: "hajj.ihram",
    sub: "menu.hajjIhramSub",
    icon: "kaaba",
  },
  "hajj-days": {
    path: "hajj-days",
    page: "hajj",
    hash: "hajj",
    title: "menu.hajjDays",
    sub: "menu.hajjDaysSub",
    icon: "kaaba",
  },
  "hajj-madinah": {
    path: "hajj-madinah",
    page: "hajj",
    hash: "madinah",
    title: "hajj.madinah",
    sub: "menu.hajjMadinahSub",
    icon: "location",
  },
  "hajj-dalil": {
    path: "hajj-dalil",
    page: "hajj",
    hash: "dalil",
    title: "hajj.guide.title",
    sub: "menu.hajjDalilSub",
    icon: "openBook",
  },
  "about-privacy": {
    path: "about-privacy",
    page: "privacy-policy.html",
    hash: "",
    file: true,
    title: "about.privacyLink",
    sub: "menu.privacySub",
    icon: "shield",
  },
  "help-contact": {
    path: "help-contact",
    page: "help",
    hash: "contact",
    title: "help.contact",
    sub: "menu.contactSub",
    icon: "mail",
  },
  "hajj-umrah": {
    path: "hajj-umrah",
    page: "hajj/umrah",
    hash: "",
    title: "nav.hajjUmrah",
    sub: "nav.hajjUmrahSub",
    icon: "kaaba",
  },
  "hajj-ifrad": {
    path: "hajj-ifrad",
    page: "hajj/ifrad",
    hash: "",
    title: "nav.hajjIfrad",
    sub: "nav.hajjTypeSub",
    icon: "kaaba",
  },
  "hajj-qiran": {
    path: "hajj-qiran",
    page: "hajj/qiran",
    hash: "",
    title: "nav.hajjQiran",
    sub: "nav.hajjTypeSub",
    icon: "kaaba",
  },
  "hajj-tamattu": {
    path: "hajj-tamattu",
    page: "hajj/tamattu",
    hash: "",
    title: "nav.hajjTamattu",
    sub: "nav.hajjTypeSub",
    icon: "kaaba",
  },
  "hajj-crowd": {
    path: "hajj-crowd",
    page: "hajj",
    hash: "crowd",
    title: "nav.hajjCrowd",
    sub: "nav.hajjCrowdSub",
    icon: "kaaba",
  },
  "hajj-live": {
    path: "hajj-live",
    page: "hajj",
    hash: "live",
    title: "nav.hajjLive",
    sub: "nav.hajjLiveSub",
    icon: "radio",
  },
  "kids-prophets": {
    path: "kids-prophets",
    page: "kids",
    hash: "prophets",
    title: "kids.prophets",
    sub: "kids.prophetsSub",
    icon: "video",
  },
  "kids-teacher": {
    path: "kids-teacher",
    page: "kids",
    hash: "teacher",
    title: "kids.teacher",
    sub: "kids.teacherSub",
    icon: "quran",
  },
  "kids-stories": {
    path: "kids-stories",
    page: "kids",
    hash: "stories",
    title: "kids.stories",
    sub: "kids.storiesSub",
    icon: "book",
  },
  sahaba: {
    path: "sahaba",
    page: "sahaba",
    hash: "",
    title: "sahaba.title",
    sub: "sahaba.sub",
    icon: "people",
  },
  "kids-heroes": {
    path: "kids-heroes",
    page: "kids/heroes",
    hash: "",
    title: "kidsHeroes.title",
    sub: "kidsHeroes.sub",
    icon: "star",
  },
  "kids-books": {
    path: "kids-books",
    page: "kids/books",
    hash: "",
    title: "kidsLearn.books",
    sub: "kidsLearn.booksSub",
    icon: "openBook",
  },
  "kids-hadith": {
    path: "kids-hadith",
    page: "kids/hadith",
    hash: "",
    title: "kidsLearn.hadith",
    sub: "kidsLearn.hadithSub",
    icon: "star",
  },
  "kids-cards": {
    path: "kids-cards",
    page: "kids/cards",
    hash: "",
    title: "kidsLearn.cards",
    sub: "kidsLearn.cardsSub",
    icon: "adhkar",
  },
  "kids-wudu": {
    path: "kids-wudu",
    page: "kids/wudu",
    hash: "",
    title: "kidsLearn.wudu",
    sub: "kidsLearn.wuduSub",
    icon: "prayer",
  },
  "kids-salah": {
    path: "kids-salah",
    page: "kids/salah",
    hash: "",
    title: "kidsLearn.salah",
    sub: "kidsLearn.salahSub",
    icon: "prayer",
  },
  "kids-islam": {
    path: "kids-islam",
    page: "kids/islam",
    hash: "",
    title: "kidsLearn.islam",
    sub: "kidsLearn.islamSub",
    icon: "kaaba",
  },
  "kids-iman": {
    path: "kids-iman",
    page: "kids/iman",
    hash: "",
    title: "kidsLearn.iman",
    sub: "kidsLearn.imanSub",
    icon: "star",
  },
  "kids-ruqyah": {
    path: "kids-ruqyah",
    page: "kids/ruqyah",
    hash: "",
    title: "ruqyah.kidsTitle",
    sub: "kids.ruqyahSub",
    icon: "shield",
  },
  "dhikr-reminders": {
    path: "dhikr-reminders",
    page: "adhkar/reminders",
    hash: "",
    title: "dhikrRem.title",
    sub: "dhikrRem.tileSub",
    icon: "alarm",
  },
  adhan: {
    path: "adhan",
    page: "prayer",
    hash: "adhan",
    title: "nav.adhanAlerts",
    sub: "nav.adhanAlertsSub",
    icon: "bell",
  },
};

const BY_PATH: ReadonlyMap<string, Section> = new Map([
  ...SECTIONS.map((s) => [s.path, s] as const),
  ...Object.values(EXTRA).map((s) => [s.path, s] as const),
]);

/** Link of a menu entry (a page, or a page plus an anchor). */
export function itemHref(locale: Locale, path: string): string {
  const x = EXTRA[path];
  if (!x) return href(locale, path);
  const base = x.file ? withBase(`/${x.page}`) : href(locale, x.page);
  return `${base}${x.query ? `?${x.query}` : ""}${x.hash ? `#${x.hash}` : ""}`;
}

/** A static page outside the app routes: link it with a plain <a>, not next/link. */
export function isFileItem(path: string): boolean {
  return EXTRA[path]?.file === true;
}

export function sectionOf(path: string): Section {
  const s = BY_PATH.get(path);
  if (!s) throw new Error(`unknown section ${path}`);
  return s;
}

/** First URL segment(s) of a group, for the active state of its menu. */
export function groupSegments(g: SiteGroup): string[] {
  return [
    ...g.items.filter((p) => !isFileItem(p)).map((p) => (EXTRA[p]?.page ?? p).split("/")[0]!),
    ...(g.also ?? []),
  ];
}

/** The group and section a path (without the locale prefix, e.g. "surah/2/") belongs to. */
export function locate(rest: string): { group: SiteGroup; section: Section | null } | null {
  const seg = rest.split("/").filter(Boolean);
  if (seg.length === 0) return null;
  const first = seg[0]!;
  for (const g of SITE_GROUPS) {
    if (!groupSegments(g).includes(first)) continue;
    const exact = g.items.find((p) => p.split("/")[0] === first) ?? null;
    return { group: g, section: exact ? sectionOf(exact) : null };
  }
  return null;
}
