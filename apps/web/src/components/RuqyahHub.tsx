import Link from "next/link";
import type { Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { renderQuranText } from "@/lib/quran-render";
import { surahName } from "@/lib/pages";
import { RUQYAH, ruqyahPage, type RuqyahPageData } from "@/lib/ruqyah";
import type { RuqyahPassage } from "./RuqyahView";
import { AyahMarker } from "./AyahMarker";
import { Icon, type IconName } from "./Icon";
import { qs, rqDuration, RUQYAH_CSS } from "./ruqyah-page";

/** Types shown on the section's first page; the rest are under «كل الأنواع». */
const FEATURED: readonly [string, IconName][] = [
  ["ayn", "eyeOff"],
  ["sihr", "shield"],
  ["ibtal-sihr", "shield"],
  ["shifa", "bandage"],
  ["walk-leg", "road"],
  ["fakk", "hand"],
  ["baqara", "quran"],
  ["yasin", "quran"],
];

/** «الرقية الشرعية» (owner 2026-11-29): short and full ruqyah on top, the kinds, the scholars' lists, children. */
export function RuqyahHub({ locale, evidence }: { locale: Locale; evidence: RuqyahPassage }) {
  const d = (n: number): string => localizeDigits(n, locale);
  const page = (id: string): RuqyahPageData => ruqyahPage(id)!;
  const hadith = RUQYAH.evidence.find((e) => e.t === "d");
  const audioCount = RUQYAH.types.filter((p) => p.audio).length;
  const tags = (p: RuqyahPageData) => (
    <small>
      {p.items ? <Icon name="openBook" size={14} /> : null} {p.audio ? <Icon name="headphones" size={14} /> : null}
    </small>
  );
  const row = (id: string, icon: IconName, sub: string) => (
    <li key={id}>
      <Link href={href(locale, `ruqyah/${id}`)} data-testid={`rq-link-${id}`}>
        <Icon name={icon} />
        <span>
          <strong>{page(id).title}</strong>
          <span className="muted small">{sub}</span>
        </span>
      </Link>
    </li>
  );
  return (
    <div data-testid="ruqyah-hub">
      <style>{RUQYAH_CSS}</style>
      <section className="card rq-evidence" data-testid="rq-evidence">
        <h2 className="section-title">{qs(locale, "evidence")}</h2>
        <p className="quran" lang="ar" dir="rtl">
          ﴿{renderQuranText(evidence.ayahs[0]!)}
          <AyahMarker n={evidence.from} locale={locale} />﴾
        </p>
        <p className="muted small" style={{ textAlign: "center" }}>
          [{surahName(evidence.s, locale)}: {d(evidence.from)}]
        </p>
        {hadith && hadith.t === "d" ? (
          <p className="hadith">
            قال ﷺ: «{hadith.text}» <span className="muted small">— {hadith.src}</span>
          </p>
        ) : null}
      </section>
      <div className="rq-main">
        {["short", "full"].map((id) => {
          const p = page(id);
          return (
            <Link key={id} href={href(locale, `ruqyah/${id}`)} data-testid={`rq-main-${id}`}>
              <strong>{p.title}</strong>
              <span>{qs(locale, "mainSub")}</span>
              {p.audio ? <span>{rqDuration(locale, p.audio.seconds, d)}</span> : null}
              <span className="rq-tags">
                <span>
                  <Icon name="openBook" size={14} /> {qs(locale, "read")}
                </span>
                <span>
                  <Icon name="headphones" size={14} /> {qs(locale, "listen")}
                </span>
              </span>
            </Link>
          );
        })}
      </div>
      <h2>{qs(locale, "types")}</h2>
      <div className="rq-types">
        {FEATURED.map(([id, icon]) => {
          const p = page(id);
          return (
            <Link key={id} href={href(locale, `ruqyah/${id}`)} data-testid={`rq-type-${id}`}>
              <Icon name={icon} />
              {p.title}
              {tags(p)}
            </Link>
          );
        })}
        <Link className="rq-all" href={href(locale, "ruqyah/types")} data-testid="rq-all">
          <Icon name="list" />
          {qs(locale, "allTypes")}
          <small>{qs(locale, "allTypesSub", { n: d(audioCount) })}</small>
        </Link>
      </div>
      <h2>{qs(locale, "books")}</h2>
      <ul className="rq-list">
        {row("ibn-baz", "openBook", qs(locale, "ibnBazSub"))}
        {row("jamia", "dua", qs(locale, "jamiaSub"))}
        {row("sihr-steps", "shield", qs(locale, "sihrSub"))}
      </ul>
      <h2>{qs(locale, "kids")}</h2>
      <ul className="rq-list">
        {row("kids-short", "kids", qs(locale, "kidsShortSub"))}
        {row("kids-full", "kids", qs(locale, "kidsFullSub"))}
      </ul>
      <p className="muted small">{qs(locale, "habashiPage")}</p>
    </div>
  );
}
