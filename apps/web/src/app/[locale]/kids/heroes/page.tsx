import type { Metadata } from "next";
import Link from "next/link";
import { isLocale, t } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { KidsHeroes } from "@/components/KidsHeroes";

const TITLE = { ar: "ركن الأبطال", en: "Heroes' corner" };
const NOTE = {
  ar: "قصص الصحابة المصوّرة، واختبار بالنجوم، وبطاقات الصحابة تجمعها.",
  en: "Companions' picture books, a quiz with stars and Companions' cards to collect.",
};

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: TITLE[isLocale(locale) ? locale : "ar"] };
}

/** «ركن الأبطال» (owner 2026-11-29) in «علّم طفلك». */
export default async function KidsHeroesPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      <nav className="crumbs">
        <Link href={href(locale, "kids")}>{t(locale, "kids.back")}</Link>
      </nav>
      <h1>{TITLE[locale]}</h1>
      <p className="muted">{NOTE[locale]}</p>
      <KidsHeroes locale={locale} />
    </>
  );
}
