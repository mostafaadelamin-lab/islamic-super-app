import type { Metadata } from "next";
import { isLocale, t } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { PreloadQuranFont } from "@/components/PreloadQuranFont";
import { RuqyahHub } from "@/components/RuqyahHub";
import { RUQYAH } from "@/lib/ruqyah";
import { ruqyahPassages } from "@/lib/server/ruqyah";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "ruqyah.title") };
}

/** «الرقية الشرعية» section (owner 2026-11-29): its own section with every kind of ruqyah, read and heard. */
export default async function RuqyahPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  const evidence = ruqyahPassages(RUQYAH.evidence)[0]!;
  return (
    <>
      <PreloadQuranFont />
      <h1>{t(locale, "ruqyah.title")}</h1>
      <RuqyahHub locale={locale} evidence={evidence} />
    </>
  );
}
