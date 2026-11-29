import type { Metadata } from "next";
import { isLocale } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { TravelerView } from "@/components/TravelerView";
import { ts } from "@/components/travel-page";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: ts(isLocale(locale) ? locale : "ar", "title") };
}

/** «رخص المسافر»: the hadith, Ibn Baz's fatwas on shortening and joining, and the travel duas. */
export default async function TravelerPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return <TravelerView locale={locale} />;
}
