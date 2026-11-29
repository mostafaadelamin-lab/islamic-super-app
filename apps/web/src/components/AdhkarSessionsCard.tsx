"use client";
import { useEffect, useState } from "react";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { withBase } from "@/lib/base-path";
import { sessionNow } from "@/lib/adhkar-now";
import type { Session } from "@/lib/adhkar";
import { Icon } from "./Icon";

const NOW = { ar: "الآن", en: "Now" } as const;

/** Page-local CSS (web rule: keep uploads small, no globals.css change). */
const CSS = `.adhkar-sessions-card {
  display: flex; flex-wrap: wrap; gap: var(--space-md); align-items: center; justify-content: space-between;
  margin: 0 0 var(--space-md); padding: var(--space-lg); border-radius: var(--radius-lg);
  background: var(--hero-bg); color: #fff; box-shadow: var(--shadow-md);
}
.adhkar-sessions-card h2 { margin: 0; color: inherit; font-size: 22px; }
.adhkar-sessions-card p { margin: 4px 0 0; opacity: .9; }
.adhkar-sessions-btns { display: flex; gap: var(--space-sm); flex-wrap: wrap; }
.adhkar-sessions-btns a {
  display: inline-flex; align-items: center; gap: 6px; min-height: var(--min-touch); padding: 0 18px;
  border-radius: var(--radius-pill); background: #fff; color: var(--primary-deep); font-weight: 600; text-decoration: none;
}
.adhkar-sessions-btns a.now { outline: 3px solid #fff; outline-offset: 2px; }
.adhkar-sessions-btns .now-tag {
  font-size: 12px; padding: 0 8px; border-radius: var(--radius-pill); background: var(--color-primary); color: #fff;
}
@media (max-width: 560px) { .adhkar-sessions-btns { width: 100%; } .adhkar-sessions-btns a { flex: 1; justify-content: center; } }
.adhkar-hub-cards { grid-template-columns: repeat(3, minmax(0, 1fr)); }
@media (max-width: 900px) { .adhkar-hub-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
.adhkar-hub-cards .tile { min-height: 88px; }
.adhkar-hub-cards .tile-icon { width: 52px; height: 52px; border-radius: 14px; }
.adhkar-hub-cards .tile-text strong { font-size: 17px; }
@media (max-width: 420px) { .adhkar-hub-cards { grid-template-columns: 1fr; } }`;

/**
 * The big «أذكار الصباح والمساء» card at the top of the adhkar hub (owner 2026-11-29): two buttons into the
 * morning / evening adhkar page, the one that fits the time (Fajr to Asr = morning) marked «الآن».
 */
export function AdhkarSessionsCard({ locale }: { locale: Locale }) {
  const [now, setNow] = useState<Session | null>(null);
  useEffect(() => setNow(sessionNow()), []);
  const page = withBase(href(locale, "adhkar/sessions"));
  return (
    <section className="adhkar-sessions-card" data-testid="adhkar-sessions-card">
      <style dangerouslySetInnerHTML={{ __html: CSS }} />
      <div>
        <h2 id="adhkar-sessions">{t(locale, "adhkar.morningEvening")}</h2>
        <p>{t(locale, "menu.adhkarSessionsSub")}</p>
      </div>
      <div className="adhkar-sessions-btns">
        {(["morning", "evening"] as const).map((s) => (
          <a
            key={s}
            className={now === s ? "now" : undefined}
            href={`${page}#${s}`}
            data-testid={`adhkar-open-${s}`}
          >
            <Icon name={s === "morning" ? "sun" : "moon"} size={18} />
            {t(locale, `adhkar.${s}Title`)}
            {now === s ? <span className="now-tag">{NOW[locale]}</span> : null}
          </a>
        ))}
      </div>
    </section>
  );
}
