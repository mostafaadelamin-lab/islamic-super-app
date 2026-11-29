import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { withBase } from "@/lib/base-path";
import { Icon, type IconName } from "@/components/Icon";
import { AdhkarSessionsCard } from "@/components/AdhkarSessionsCard";

/** Sheikh Mishary Alafasy's morning and evening adhkar, the same recordings the app ships offline. */
export const ADHKAR_AUDIO = {
  morning: "/audio/adhkar_morning_alafasy.mp3",
  evening: "/audio/adhkar_evening_alafasy.mp3",
} as const;

/** Page-local subtitles (no new keys in the shared i18n files). */
const SUB = {
  kids: { ar: "تحصين الأطفال بما كان النبي ﷺ يعوّذ به", en: "What the Prophet ﷺ recited over children" },
  listen: { ar: "بصوت الشيخ مشاري راشد العفاسي", en: "Recited by Sheikh Mishary Alafasy" },
} as const;

/**
 * The adhkar hub (owner 2026-11-29): a clean index. On top, the morning / evening adhkar; then one big card
 * for each part of the section. The daily adhkar and duas by occasion live inside Hisn al-Muslim, so they
 * are not repeated here.
 */
export function AdhkarHub({ locale }: { locale: Locale }) {
  type Card = { path: string; title: string; sub: string; icon: IconName; testid?: string };
  const cards: readonly Card[] = [
    { path: "hisn", title: t(locale, "hisn.title"), sub: t(locale, "hisn.intro"), icon: "hisn" },
    { path: "tasbih", title: t(locale, "tasbih.title"), sub: t(locale, "home.tile.tasbihSub"), icon: "beads" },
    { path: "ruqyah", title: t(locale, "ruqyah.title"), sub: t(locale, "ruqyah.tileSub"), icon: "shield" },
    { path: "kids/ruqyah", title: t(locale, "ruqyah.kidsTitle"), sub: SUB.kids[locale], icon: "kids" },
    {
      path: "adhkar/reminders",
      title: t(locale, "dhikrRem.title"),
      sub: t(locale, "dhikrRem.enable"),
      icon: "alarm",
      testid: "open-dhikr-reminders",
    },
  ];
  // Alafasy's whole recording plays inside the morning / evening adhkar (owner 2026-11-27).
  const listen: Card = {
    path: "adhkar/sessions/#now-listen",
    title: t(locale, "adhkar.listenHeader"),
    sub: SUB.listen[locale],
    icon: "headphones",
    testid: "adhkar-audio",
  };
  const tile = (c: Card): React.JSX.Element => (
    <a
      className="tile"
      href={withBase(c.path.includes("#") ? `/${locale}/${c.path}` : href(locale, c.path))}
      data-testid={c.testid ?? `adhkar-hub-${c.path}`}
    >
      <span className="tile-icon">
        <Icon name={c.icon} />
      </span>
      <span className="tile-text">
        <strong>{c.title}</strong>
        <span className="muted small">{c.sub}</span>
      </span>
    </a>
  );
  return (
    <section className="adhkar-hub" data-testid="adhkar-hub">
      <AdhkarSessionsCard locale={locale} />
      <ul className="tiles adhkar-hub-cards">
        {cards.map((c) => (
          <li key={c.path}>{tile(c)}</li>
        ))}
        <li id="adhkar-listen">{tile(listen)}</li>
      </ul>
    </section>
  );
}
