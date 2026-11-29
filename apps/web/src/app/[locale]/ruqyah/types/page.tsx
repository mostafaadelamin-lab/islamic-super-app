import type { Metadata } from "next";
import Link from "next/link";
import { isLocale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { SeriesPlayer } from "@/components/SeriesPlayer";
import { Icon } from "@/components/Icon";
import { qs, RUQYAH_CSS } from "@/components/ruqyah-page";
import { RUQYAH, ruqyahSeries } from "@/lib/ruqyah";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: qs(isLocale(locale) ? locale : "ar", "allTypes") };
}

/** Every kind of ruqyah Sheikh al-Habashi recorded, by group: listen, resume, download; the ones with text link to it. */
export default async function RuqyahTypesPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  const by = "الشيخ خالد الحبشي";
  const groups = [{ id: "main", title: "الرقية" }, ...RUQYAH.groups];
  return (
    <>
      <style>{RUQYAH_CSS}</style>
      <nav className="crumbs">
        <Link href={href(locale, "ruqyah")}>{qs(locale, "back")}</Link>
      </nav>
      <h1>{qs(locale, "allTypes")}</h1>
      <p className="muted">{qs(locale, "habashiPage")}</p>
      <nav className="rq-chips" aria-label={qs(locale, "types")}>
        {groups.map((g) => (
          <a key={g.id} className="chip" href={`#${g.id}`}>
            {g.title}
          </a>
        ))}
      </nav>
      <section className="card">
        <h2 className="section-title">{qs(locale, "readable")}</h2>
        <ul className="rq-list">
          {RUQYAH.types
            .filter((p) => p.items)
            .map((p) => (
              <li key={p.id}>
                <Link href={href(locale, `ruqyah/${p.id}`)} data-testid={`rq-text-${p.id}`}>
                  <Icon name="openBook" />
                  <span>
                    <strong>{p.title}</strong>
                    <span className="muted small">{qs(locale, p.audio ? "textToo" : "textOnly")}</span>
                  </span>
                </Link>
              </li>
            ))}
        </ul>
      </section>
      {groups.map((g) => (
        <div key={g.id} id={g.id}>
          <SeriesPlayer
            locale={locale}
            series={ruqyahSeries(g.id, g.title, RUQYAH.types.filter((p) => p.group === g.id), by)}
            hideSource
          />
        </div>
      ))}
    </>
  );
}
