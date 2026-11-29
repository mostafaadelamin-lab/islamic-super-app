"use client";
import Link from "next/link";
import { useEffect, useState } from "react";
import type { Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { shareDhikr } from "@/lib/dhikr-share";
import { addRecent, readRecent, rukhasIcon, topicById } from "@/lib/rukhas";
import { Icon } from "./Icon";
import { rs } from "./rukhas-page";

/** «آخر ما قرأت»: the last topics opened in this browser (hidden until there is one). */
export function RukhasRecent({ locale }: { locale: Locale }) {
  const [ids, setIds] = useState<string[]>([]);
  useEffect(() => setIds(readRecent()), []);
  const topics = ids.map((id) => topicById(id)).filter((t) => t !== undefined);
  if (!topics.length) return null;
  const ar = locale === "ar";
  return (
    <section className="card" data-testid="rukhas-recent" style={{ marginBottom: "var(--space-md)" }}>
      <h2 className="section-title">{rs(locale, "recent")}</h2>
      <ul className="rk-topics">
        {topics.map((t) => (
          <li key={t.id}>
            <Link
              className="rk-topic"
              href={href(locale, `rukhas/${t.id}`)}
              data-testid={`rukhas-recent-${t.id}`}
            >
              <Icon name={rukhasIcon(t.icon)} />
              <span>
                <strong>{ar ? t.titleAr : t.titleEn}</strong>
                <span className="muted small">{ar ? t.subAr : t.subEn}</span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </section>
  );
}

/** Records the open topic for «آخر ما قرأت». */
export function RukhasVisit({ topic }: { topic: string }) {
  useEffect(() => addRecent(topic), [topic]);
  return null;
}

/** Share sheet (or the clipboard) with the question, the answer and the link to the fatwa. */
export function FatwaShare({ locale, id, text }: { locale: Locale; id: number; text: string }) {
  const [copied, setCopied] = useState(false);
  return (
    <>
      <button
        type="button"
        className="btn btn-sm"
        data-testid={`fatwa-${id}-share`}
        onClick={async () => setCopied((await shareDhikr(text)) === "copied")}
      >
        <Icon name="share" /> {rs(locale, "share")}
      </button>
      {copied ? (
        <span role="status" className="muted small">
          {rs(locale, "copied")}
        </span>
      ) : null}
    </>
  );
}
