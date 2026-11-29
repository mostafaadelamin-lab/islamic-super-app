import type { Metadata } from "next";
import Link from "next/link";
import { isLocale, t } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { QuranIndex } from "@/components/QuranIndex";
import { GoToPage } from "@/components/GoToPage";
import { ContinueReading } from "@/components/ContinueReading";
import { Icon } from "@/components/Icon";

/** The highlighted entry card: the site's hero colours with a gold edge and icon. */
const FEATURE_CSS = `
.quran-feature{display:flex;align-items:center;gap:var(--space-md);margin-bottom:var(--space-md);
  background:linear-gradient(135deg,var(--brand-hero-top),var(--brand-hero-deep));color:#fff;
  border:2px solid var(--brand-gold);box-shadow:0 6px 18px rgb(var(--brand-shadow-rgb) / 0.25);text-decoration:none}
.quran-feature .tile-icon{background:var(--brand-gold);color:var(--brand-hero-deep)}
.quran-feature .tile-text{flex:1}
.quran-feature strong{color:var(--brand-gold-soft);font-size:var(--font-size-md)}
.quran-feature .small{color:#fff;opacity:.9}
.quran-feature-go{color:var(--brand-gold);display:inline-flex}
.quran-feature:hover,.quran-feature:focus-visible{filter:brightness(1.12)}
`;

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "quran.index") };
}

export default async function QuranIndexPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      {/* Owner 2026-11-28/29: «أحكام التلاوة والتجويد» above the index, as in the app (surah_list_screen.dart). */}
      {/* Owner 2026-11-29: a distinct colour so visitors notice it (page-local CSS keeps the upload small). */}
      <style>{FEATURE_CSS}</style>
      <Link
        className="card tile quran-feature"
        href={`${href(locale, "lessons")}?topic=tajweed`}
        data-testid="quran-tajweed"
      >
        <span className="tile-icon">
          <Icon name="openBook" />
        </span>
        <span className="tile-text">
          <strong>{t(locale, "menu.quranTajweed")}</strong>
          <span className="small">{t(locale, "menu.quranTajweedSub")}</span>
        </span>
        <span className="quran-feature-go" aria-hidden="true">
          <Icon name="chevron" size={20} />
        </span>
      </Link>
      <QuranIndex locale={locale} />
      <ContinueReading locale={locale} />
      <section className="card" aria-label={t(locale, "quran.pages")}>
        <div className="row" style={{ justifyContent: "space-between" }}>
          <Link className="btn" href={href(locale, "page/1")}>
            {t(locale, "quran.openMushaf")}
          </Link>
          <GoToPage locale={locale} />
        </div>
      </section>
    </>
  );
}
