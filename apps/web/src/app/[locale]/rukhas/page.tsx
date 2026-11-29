import type { Metadata } from "next";
import { isLocale, t } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { RukhasHub } from "@/components/RukhasView";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "rukhas.title") };
}

/** «الرُّخَص الشرعية» (owner 2026-11-29): Ibn Baz's fatwas on travel, prayer and fasting concessions. */
export default async function RukhasPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return <RukhasHub locale={locale} />;
}
