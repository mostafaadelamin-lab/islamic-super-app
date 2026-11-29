import type { Metadata } from "next";
import { isLocale, t } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { AdhkarHub } from "@/components/AdhkarHub";
import { TravelAlertCard, TravelDuaCard } from "@/components/TravelClient";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "adhkar.title") };
}

export default async function AdhkarPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      <h1>{t(locale, "adhkar.hubTitle")}</h1>
      {/* Owner 2026-11-29: the morning / evening adhkar have a page of their own (adhkar/sessions). */}
      <AdhkarHub locale={locale} />
      {/* «دعاء الركوب والسفر» and the traveller's notice (owner 2026-11-29). */}
      <div className="tv-grid" id="travel">
        <TravelDuaCard locale={locale} />
        <TravelAlertCard locale={locale} />
      </div>
    </>
  );
}
