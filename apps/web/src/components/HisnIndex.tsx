"use client";
import Link from "next/link";
import { useEffect, useState } from "react";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { filterHisn, type ChapterTitle } from "@/lib/hisn-filter";
import { Icon, type IconName } from "./Icon";

/**
 * Owner 2026-11-29: Hisn al-Muslim holds the adhkar section's categories, in two groups (the same as the
 * app): the daily adhkar and the duas by occasion. A category opens its chapters below; «الكل» shows all.
 */
const GROUPS = [
  { key: "adhkar.daily", anchor: "adhkar-daily", ids: ["morningEvening", "sleep", "prayer", "remembrance"] },
  {
    key: "adhkar.duas",
    anchor: "adhkar-duas",
    ids: ["hardship", "illness", "travel", "home", "food", "people", "nature", "hajj"],
  },
] as const;
const ICONS: Readonly<Record<string, IconName>> = {
  morningEvening: "sunHigh",
  sleep: "moon",
  prayer: "prayer",
  remembrance: "beads",
  hardship: "dua",
  illness: "shield",
  travel: "location",
  home: "home",
  food: "calendarCheck",
  people: "kids",
  nature: "sunset",
  hajj: "kaaba",
};
const ALL_TITLE = { ar: "كل الأبواب", en: "All chapters" } as const;
const CSS = `.hisn-group { display: flex; align-items: center; justify-content: space-between; gap: var(--space-sm);
  font-size: 17px; margin: var(--space-lg) 0 var(--space-sm); }
#hisn-all { scroll-margin-top: 140px; }
.hisn-cats { grid-template-columns: repeat(auto-fill, minmax(210px, 1fr)); }
.hisn-cats .tile { width: 100%; font: inherit; text-align: start; cursor: pointer; }
.hisn-cats .tile-text { flex: 1; }
.hisn-cats .tile[aria-pressed="true"] { border: 2px solid var(--color-primary); background: var(--color-verse-highlight); }
.hisn-count { font-size: 12px; min-width: 26px; padding: 2px 8px; border-radius: var(--radius-pill);
  background: var(--color-verse-highlight); color: var(--color-primary); text-align: center; }`;

export interface SectionChips {
  id: string;
  chapters: readonly number[];
}

export function HisnIndex({
  locale,
  chapters,
  sections = [],
}: {
  locale: Locale;
  chapters: readonly ChapterTitle[];
  sections?: readonly SectionChips[];
}) {
  const [q, setQ] = useState("");
  const [section, setSection] = useState<string | null>(null);
  // /hisn/#sleep opens that section (links from the adhkar page, like the app's adhkar hub).
  useEffect(() => {
    const pick = (): void => {
      const id = decodeURIComponent(window.location.hash.slice(1));
      if (sections.some((x) => x.id === id)) setSection(id);
    };
    pick();
    window.addEventListener("hashchange", pick);
    return () => window.removeEventListener("hashchange", pick);
  }, [sections]);
  const pickSection = (id: string | null): void => {
    setSection(id);
    window.history.replaceState(window.history.state, "", id ? `#${id}` : window.location.pathname);
    document.getElementById("hisn-all")?.scrollIntoView?.({ block: "start", behavior: "smooth" });
  };
  const inSection = sections.find((x) => x.id === section)?.chapters;
  const list = filterHisn(q, inSection ? chapters.filter((c) => inSection.includes(c.id)) : chapters);
  return (
    <>
      <style dangerouslySetInnerHTML={{ __html: CSS }} />
      <div className="field">
        <label htmlFor="hisn-filter">{t(locale, "hisn.filter")}</label>
        <input
          id="hisn-filter"
          type="search"
          dir="rtl"
          lang="ar"
          value={q}
          onChange={(e) => setQ(e.target.value)}
          autoComplete="off"
        />
      </div>
      {sections.length > 0 ? (
        <div role="group" aria-label={t(locale, "hisn.sections")} data-testid="hisn-sections">
          {GROUPS.map((g) => {
            const ids = g.ids.filter((id) => sections.some((x) => x.id === id));
            return ids.length === 0 ? null : (
              <div key={g.key}>
                <h2 id={g.anchor} className="hisn-group">
                  {t(locale, g.key)}
                </h2>
                <ul className="tiles hisn-cats">
                  {ids.map((id) => {
                    const n = sections.find((x) => x.id === id)!.chapters.length;
                    return (
                      <li key={id}>
                        <button
                          type="button"
                          className="tile"
                          aria-pressed={section === id}
                          onClick={() => pickSection(id)}
                          data-testid={`hisn-section-${id}`}
                        >
                          <span className="tile-icon">
                            <Icon name={ICONS[id] ?? "dua"} />
                          </span>
                          <span className="tile-text">
                            <strong>{t(locale, `hisn.section.${id}`)}</strong>
                          </span>
                          <span className="hisn-count">{localizeDigits(n, locale)}</span>
                        </button>
                      </li>
                    );
                  })}
                </ul>
              </div>
            );
          })}
          <h2 id="hisn-all" className="hisn-group">
            {section ? t(locale, `hisn.section.${section}`) : ALL_TITLE[locale]}
            {section ? (
              <button
                type="button"
                className="btn btn-sm"
                onClick={() => pickSection(null)}
                data-testid="hisn-section-all"
              >
                {t(locale, "hisn.section.all")}
              </button>
            ) : null}
          </h2>
        </div>
      ) : null}
      {list.length === 0 ? (
        <p className="muted" role="status">
          {t(locale, "hisn.none")}
        </p>
      ) : null}
      <ol className="list-links" data-testid="hisn-list">
        {list.map((c) => (
          <li key={c.id}>
            <Link href={href(locale, `hisn/${c.id}`)} prefetch={false}>
              <span className="num-badge">{localizeDigits(c.id, locale)}</span>
              <span lang="ar">{c.title}</span>
            </Link>
          </li>
        ))}
      </ol>
    </>
  );
}
