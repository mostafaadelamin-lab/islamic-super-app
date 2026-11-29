import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { isLocale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { PreloadQuranFont } from "@/components/PreloadQuranFont";
import { RuqyahView } from "@/components/RuqyahView";
import { qs, RUQYAH_CSS } from "@/components/ruqyah-page";
import { KIDS } from "@/lib/kids";
import { RUQYAH, ruqyahPage, ruqyahPages, ruqyahSeries } from "@/lib/ruqyah";
import { ruqyahPassages } from "@/lib/server/ruqyah";

export const dynamicParams = false;

type Params = Promise<{ locale: string; id: string }>;

export function generateStaticParams(): { id: string }[] {
  return ruqyahPages().map((p) => ({ id: p.id }));
}

export async function generateMetadata({ params }: { params: Params }): Promise<Metadata> {
  const { id } = await params;
  const p = ruqyahPage(id);
  return p ? { title: p.title } : {};
}

/** One ruqyah: its recording on top (listen, download for offline), then the text with a counter on repeats. */
export default async function RuqyahItemPage({ params }: { params: Params }) {
  const { locale, id } = await params;
  const p = ruqyahPage(id);
  if (!isLocale(locale) || !p) notFound();
  const items = p.items ?? [];
  const habashi = RUQYAH.types.some((x) => x.id === p.id);
  const by = p.audio?.by ?? "";
  const series = p.audio ? ruqyahSeries(p.id, `${p.title} — ${qs(locale, "listen")}`, [p], by) : undefined;
  const note = [
    habashi ? qs(locale, "habashiPage") : null,
    habashi && items.length > 0 ? qs(locale, "habashiText") : null,
    habashi && items.length === 0 ? qs(locale, "audioOnly") : null,
    !habashi && p.audio ? qs(locale, "madeAudio") : null,
    p.src ? qs(locale, "source", { src: p.src }) : null,
  ]
    .filter(Boolean)
    .join(" ");
  return (
    <>
      <PreloadQuranFont />
      <style>{RUQYAH_CSS}</style>
      <nav className="crumbs">
        <Link href={href(locale, "ruqyah")}>{qs(locale, "back")}</Link>
      </nav>
      <h1>{p.title}</h1>
      <RuqyahView
        locale={locale}
        kids={p.id.startsWith("kids")}
        items={items}
        passages={ruqyahPassages(items)}
        series={series}
        note={note}
        {...(p.id === "ibn-baz" && KIDS.ruqyah.full ? { full: KIDS.ruqyah.full } : {})}
      />
    </>
  );
}
