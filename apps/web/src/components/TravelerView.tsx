import Link from "next/link";
import type { Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { ALL_TOPICS, rukhasIcon, topicById, type Fatwa } from "@/lib/rukhas";
import { TRAVEL } from "@/lib/travel";
import { Icon } from "./Icon";
import { FatwaCard } from "./RukhasView";
import { TravelAlertCard, TravelDuaCard } from "./TravelClient";
import { RUKHAS_CSS as RK_CSS } from "./rukhas-page";
import { TRAVEL_CSS, ts } from "./travel-page";

const L = (locale: Locale, ar: string, en: string): string => (locale === "ar" ? ar : en);

function fatwa(id: number): Fatwa | undefined {
  for (const t of ALL_TOPICS) {
    const f = t.fatwas.find((x) => x.id === id);
    if (f) return f;
  }
  return undefined;
}

/**
 * «رخص المسافر» (owner 2026-11-29): where the traveller's notice leads. The hadith from Sahih Muslim, then
 * Ibn Baz's fatwas as in «الرخص الشرعية» (verbatim), the travel topics, and the travel duas.
 */
export function TravelerView({ locale }: { locale: Locale }) {
  const h = TRAVEL.hadith;
  const explain = TRAVEL.explain.map(fatwa).filter((f): f is Fatwa => f !== undefined);
  const topics = TRAVEL.topics.map(topicById).filter((t) => t !== undefined);
  return (
    <>
      <style>{RK_CSS}</style>
      <style>{TRAVEL_CSS}</style>
      <h1 data-testid="traveler-title">{ts(locale, "title")}</h1>
      <p className="tv-hero">
        <span className="rk-badge">
          <Icon name="plane" size={26} />
        </span>
        <span>{ts(locale, "intro", { km: localizeDigits(TRAVEL.distanceKm, locale) })}</span>
      </p>
      <section className="card" data-testid="traveler-hadith">
        <h2 className="section-title">{ts(locale, "hadith")}</h2>
        <p className="tv-hadith" lang="ar" dir="rtl">
          {h.text}
        </p>
        <p className="tv-row">
          <span className="muted small">{L(locale, h.sourceAr, h.sourceEn)}</span>
          <a className="btn btn-sm" href={h.url} target="_blank" rel="noopener noreferrer">
            <Icon name="external" /> {ts(locale, "source")}
          </a>
        </p>
      </section>
      <h2>{ts(locale, "explain")}</h2>
      {explain.map((f) => (
        <FatwaCard key={f.id} locale={locale} fatwa={f} />
      ))}
      <h2>{ts(locale, "topics")}</h2>
      <ul className="rk-topics" data-testid="traveler-topics">
        {topics.map((tp) => (
          <li key={tp.id}>
            <Link className="rk-topic" href={href(locale, `rukhas/${tp.id}`)}>
              <Icon name={rukhasIcon(tp.icon)} />
              <span>
                <strong>{L(locale, tp.titleAr, tp.titleEn)}</strong>
                <span className="muted small">{L(locale, tp.subAr, tp.subEn)}</span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
      <div className="tv-grid">
        <TravelDuaCard locale={locale} initial="travel" />
        <TravelAlertCard locale={locale} />
      </div>
    </>
  );
}
