import Link from "next/link";
import type { ReactNode } from "react";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import {
  CATEGORIES,
  GENERAL_ID,
  RUKHAS,
  nextTopic,
  rukhasIcon,
  sectionOf,
  shareText,
  type Fatwa,
  type FatwaRun,
  type RukhsaSection,
  type RukhsaTopic,
} from "@/lib/rukhas";
import { Icon } from "./Icon";
import { FatwaShare, RukhasRecent, RukhasVisit } from "./RukhasClient";
import { RUKHAS_CSS, rs } from "./rukhas-page";
import { ts } from "./travel-page";

const L = (locale: Locale, ar: string, en: string): string => (locale === "ar" ? ar : en);

function TopicLink({ locale, topic, current }: { locale: Locale; topic: RukhsaTopic; current?: boolean }) {
  return (
    <Link
      className="rk-topic"
      href={href(locale, `rukhas/${topic.id}`)}
      data-testid={`rukhas-topic-${topic.id}`}
      aria-current={current ? "page" : undefined}
    >
      <Icon name={rukhasIcon(topic.icon)} />
      <span>
        <strong>{L(locale, topic.titleAr, topic.titleEn)}</strong>
        <span className="muted small">{L(locale, topic.subAr, topic.subEn)}</span>
      </span>
    </Link>
  );
}

/** The hub: the intro card, then travel / prayer / fasting with all their topics, then «آخر ما قرأت». */
export function RukhasHub({ locale }: { locale: Locale }) {
  const general = RUKHAS.sections.find((s) => s.id === GENERAL_ID)?.topics[0];
  return (
    <>
      <style>{RUKHAS_CSS}</style>
      <h1>{t(locale, "rukhas.title")}</h1>
      {locale !== "ar" ? <p className="alert">{rs(locale, "arabicOnly")}</p> : null}
      {general ? (
        <Link
          className="card rk-intro"
          href={href(locale, `rukhas/${general.id}`)}
          data-testid="rukhas-intro"
        >
          <span className="rk-badge">
            <Icon name="openBook" size={26} />
          </span>
          <span style={{ flex: 1 }}>
            <strong>{rs(locale, "introTitle")}</strong>
            <p className="muted small">{rs(locale, "introBody")}</p>
          </span>
          <span className="btn btn-sm">{rs(locale, "introOpen")}</span>
        </Link>
      ) : null}
      <Link className="card rk-intro" href={href(locale, "rukhas/traveler")} data-testid="rukhas-traveler">
        <span className="rk-badge">
          <Icon name="plane" size={26} />
        </span>
        <span style={{ flex: 1 }}>
          <strong>{ts(locale, "entry")}</strong>
          <p className="muted small">{ts(locale, "entrySub")}</p>
        </span>
        <Icon name="chevron" />
      </Link>
      <RukhasRecent locale={locale} />
      <div className="rk-sections">
        {CATEGORIES.map((s) => (
          <section key={s.id} className="card" data-testid={`rukhas-section-${s.id}`}>
            <div className="rk-section-head">
              <span className="rk-badge">
                <Icon name={rukhasIcon(s.icon)} size={26} />
              </span>
              <span>
                <h2>{L(locale, s.titleAr, s.titleEn)}</h2>
                <span className="muted small">
                  {rs(locale, "topicsCount", { n: localizeDigits(s.topics.length, locale) })}
                </span>
              </span>
            </div>
            <ul className="rk-topics">
              {s.topics.map((tp) => (
                <li key={tp.id}>
                  <TopicLink locale={locale} topic={tp} />
                </li>
              ))}
            </ul>
          </section>
        ))}
      </div>
      <p className="muted small" data-testid="rukhas-verbatim">
        {rs(locale, "verbatim")}
      </p>
    </>
  );
}

function runs(list: readonly FatwaRun[]): ReactNode[] {
  return list.map((r, i) => {
    switch (r.k) {
      case "aaya":
        return (
          <span key={i} className="rk-aaya">
            {r.t}
          </span>
        );
      case "hadith":
        return (
          <span key={i} className="rk-hadith">
            {r.t}
          </span>
        );
      case "hon":
        return (
          <small key={i} className="rk-hon">
            {r.t}
          </small>
        );
      case "fn":
        return <sup key={i}>[{r.n}]</sup>;
      default:
        return r.t;
    }
  });
}

/** One fatwa: the question and the answer as on binbaz.org.sa, the sheikh's recording, footnotes and source. */
export function FatwaCard({ locale, fatwa }: { locale: Locale; fatwa: Fatwa }) {
  const f = fatwa;
  return (
    <article className="card rk-fatwa" id={`fatwa-${f.id}`} data-testid={`fatwa-${f.id}`} lang="ar" dir="rtl">
      <h2>{f.title}</h2>
      <p className="rk-label">{rs("ar", "question")}</p>
      <p className="rk-text">{runs(f.question)}</p>
      <p className="rk-label">{rs("ar", "answer")}</p>
      {f.answer.map((p, i) => (
        <p key={i} className="rk-text">
          {runs(p)}
        </p>
      ))}
      {f.audio ? (
        <div className="rk-audio" data-testid={`fatwa-${f.id}-audio`}>
          <p>
            <Icon name="headphones" /> {rs("ar", "listen")}
          </p>
          <audio controls preload="none" src={f.audio} />
        </div>
      ) : null}
      {f.notes.length ? (
        <div className="rk-notes">
          <ol>
            {f.notes.map((n, i) => (
              <li key={i}>{n}</li>
            ))}
          </ol>
        </div>
      ) : null}
      <div className="rk-foot" dir={locale === "ar" ? "rtl" : "ltr"} lang={locale}>
        <span className="muted small">
          {rs(locale, "sourceName")}
          {f.collection ? ` · ${f.collection}` : ""}
        </span>
        <FatwaShare locale={locale} id={f.id} text={shareText(f)} />
        <a
          className="btn btn-sm"
          href={f.url}
          target="_blank"
          rel="noopener noreferrer"
          data-testid={`fatwa-${f.id}-source`}
        >
          <Icon name="external" /> {rs(locale, "source")}
        </a>
      </div>
    </article>
  );
}

/** A topic: the categories as chips and the section's topics on the side; its fatwas; then the next topic. */
export function RukhasTopicView({ locale, topic }: { locale: Locale; topic: RukhsaTopic }) {
  const section = sectionOf(topic.id) as RukhsaSection;
  const next = nextTopic(topic.id);
  return (
    <>
      <style>{RUKHAS_CSS}</style>
      <RukhasVisit topic={topic.id} />
      <h1 data-testid="rukhas-topic-title">{L(locale, topic.titleAr, topic.titleEn)}</h1>
      <p className="muted">{L(locale, topic.subAr, topic.subEn)}</p>
      {locale !== "ar" ? <p className="alert">{rs(locale, "arabicOnly")}</p> : null}
      <div className="rk-layout">
        <aside className="rk-aside" aria-label={rs(locale, "topics")}>
          <nav className="chips rk-chips">
            {CATEGORIES.map((s) => (
              <Link
                key={s.id}
                className="chip"
                href={href(locale, `rukhas/${s.topics[0]?.id ?? ""}`)}
                aria-pressed={s.id === section.id ? "true" : "false"}
                data-testid={`rukhas-chip-${s.id}`}
              >
                {L(locale, s.titleAr, s.titleEn)}
              </Link>
            ))}
          </nav>
          <ul className="rk-topics">
            {section.topics.map((tp) => (
              <li key={tp.id}>
                <TopicLink locale={locale} topic={tp} current={tp.id === topic.id} />
              </li>
            ))}
          </ul>
        </aside>
        <div>
          <p className="muted small">
            {rs(locale, "fatwasCount", { n: localizeDigits(topic.fatwas.length, locale) })}
          </p>
          {topic.fatwas.map((f) => (
            <FatwaCard key={f.id} locale={locale} fatwa={f} />
          ))}
          {next ? (
            <p className="rk-next">
              <Link
                className="btn btn-primary"
                href={href(locale, `rukhas/${next.id}`)}
                data-testid="rukhas-next"
              >
                {rs(locale, "next", { title: L(locale, next.titleAr, next.titleEn) })}
              </Link>
            </p>
          ) : null}
          <p className="muted small">{rs(locale, "verbatim")}</p>
        </div>
      </div>
    </>
  );
}
