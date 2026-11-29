import type { Metadata } from "next";
import adhkar from "@/generated/adhkar.json";
import { isLocale, t } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { AdhkarView } from "@/components/AdhkarView";
import { adhkarExtras } from "@/lib/dhikr-extras";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "adhkar.morningEvening") };
}

/**
 * «أذكار الصباح والمساء» on a page of its own (owner 2026-11-29): opening it from the menu, the home page or
 * the adhkar hub shows only the صباح / مساء switch and the adhkar, not the whole hub above them.
 */
export default async function AdhkarSessionsPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  const items = (adhkar as { items: string[] }).items;
  return (
    <>
      <h1 id="adhkar-sessions">{t(locale, "adhkar.morningEvening")}</h1>
      <AdhkarView locale={locale} items={items} extras={adhkarExtras(items.length)} />
    </>
  );
}
