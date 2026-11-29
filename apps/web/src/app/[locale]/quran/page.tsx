import type { Metadata } from "next";
import Link from "next/link";
import { isLocale, t } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { QuranIndex } from "@/components/QuranIndex";
import { GoToPage } from "@/components/GoToPage";
import { ContinueReading } from "@/components/ContinueReading";
import { Icon } from "@/components/Icon";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "quran.index") };
}

export default async function QuranIndexPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      {/* Owner 2026-11-28/29: «أحكام التلاوة والتجويد» above the index, as in the app (surah_list_screen.dart). */}
      <Link
        className="card tile"
        href={`${href(locale, "lessons")}?topic=tajweed`}
        data-testid="quran-tajweed"
        style={{ marginBottom: "var(--space-md)" }}
      >
        <span className="tile-icon">
          <Icon name="openBook" />
        </span>
        <span className="tile-text">
          <strong>{t(locale, "menu.quranTajweed")}</strong>
          <span className="muted small">{t(locale, "menu.quranTajweedSub")}</span>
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
