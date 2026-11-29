import type { Metadata } from "next";
import { isLocale } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { SahabaView } from "@/components/SahabaView";
import { sahabaStr } from "@/components/sahaba-strings";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: sahabaStr(isLocale(locale) ? locale : "ar").title };
}

/** «الصحابة والقصص» (owner 2026-11-29), under «افهم دينك». */
export default async function SahabaPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      <h1>{sahabaStr(locale).title}</h1>
      <SahabaView locale={locale} />
    </>
  );
}
