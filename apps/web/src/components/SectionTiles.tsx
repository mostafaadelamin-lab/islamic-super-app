import Link from "next/link";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { Icon, type IconName } from "./Icon";

export interface Section {
  path: string;
  title: string;
  sub: string;
  icon: IconName;
}

/** Every section of the app, in the order shown on the home screen and the "More" page. */
export const SECTIONS: readonly Section[] = [
  { path: "page/1", title: "home.tile.mushaf", sub: "home.tile.mushafSub", icon: "quran" },
  { path: "quran", title: "quran.surahs", sub: "home.tile.surahsSub", icon: "surahs" },
  { path: "khatma", title: "khatma.title", sub: "khatma.tileSub", icon: "khatma" },
  { path: "adhkar", title: "adhkar.title", sub: "home.tile.adhkarSub", icon: "dua" },
  { path: "hisn", title: "hisn.title", sub: "home.tile.hisnSub", icon: "hisn" },
  { path: "ruqyah", title: "ruqyah.title", sub: "ruqyah.tileSub", icon: "shield" },
  { path: "asma", title: "asma.title", sub: "asma.tileSub", icon: "star" },
  { path: "tasbih", title: "tasbih.title", sub: "home.tile.tasbihSub", icon: "beads" },
  { path: "tracker", title: "worship.title", sub: "worship.tileSub", icon: "calendarCheck" },
  { path: "qibla", title: "qibla.title", sub: "home.tile.qiblaSub", icon: "compass" },
  { path: "mosques", title: "mosques.title", sub: "home.tile.mosquesSub", icon: "location" },
  { path: "tafsir", title: "tafsirLib.title", sub: "tafsirLib.tileSub", icon: "book" },
  { path: "hadith", title: "hadith.title", sub: "hadith.tileSub", icon: "book" },
  { path: "rukhas", title: "rukhas.title", sub: "rukhas.tileSub", icon: "plane" },
  { path: "zakat", title: "zakat.title", sub: "zakat.tileSub", icon: "zakat" },
  { path: "hajj", title: "hajj.title", sub: "home.tile.hajjSub", icon: "kaaba" },
  { path: "kids", title: "kids.title", sub: "kids.tileSub", icon: "kids" },
  { path: "library", title: "library.title", sub: "library.tileSub", icon: "headphones" },
  { path: "stories", title: "stories.title", sub: "home.tile.storiesSub", icon: "headphones" },
  { path: "nasheeds", title: "nasheeds.title", sub: "nasheeds.tileSub", icon: "headphones" },
  { path: "lessons", title: "lessons.title", sub: "lessons.tileSub", icon: "headphones" },
  { path: "sharawi", title: "sharawi.section", sub: "sharawi.tileSub", icon: "book" },
  { path: "podcast", title: "podcast.title", sub: "podcast.tileSub", icon: "headphones" },
  { path: "reels", title: "reels.title", sub: "home.tile.reelsSub", icon: "reels" },
  { path: "prayer", title: "prayer.title", sub: "home.tile.prayerSub", icon: "prayer" },
  { path: "search", title: "quran.search", sub: "quran.searchHint", icon: "search" },
  { path: "bookmarks", title: "bookmarks.title", sub: "home.tile.bookmarksSub", icon: "bookmarks" },
  { path: "settings", title: "settings.title", sub: "home.tile.settingsSub", icon: "settings" },
  { path: "help", title: "help.title", sub: "help.tileSub", icon: "help" },
  { path: "about", title: "about.title", sub: "home.tile.aboutSub", icon: "info" },
];

export function SectionTiles({
  locale,
  paths,
  testId = "section-tiles",
}: {
  locale: Locale;
  paths?: readonly string[];
  testId?: string;
}) {
  const list = paths ? SECTIONS.filter((s) => paths.includes(s.path)) : SECTIONS;
  return (
    <ul className="tiles" data-testid={testId}>
      {list.map((s) => (
        <li key={s.path}>
          <Link className="tile" href={href(locale, s.path)} data-section={s.path}>
            <span className="tile-icon">
              <Icon name={s.icon} />
            </span>
            <span className="tile-text">
              <strong>{t(locale, s.title)}</strong>
              <span className="muted small">{t(locale, s.sub)}</span>
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}
