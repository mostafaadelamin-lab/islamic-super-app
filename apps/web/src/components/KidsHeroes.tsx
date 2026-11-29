"use client";
import { useEffect, useState } from "react";
import Link from "next/link";
import type { Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { href } from "@/lib/locale-path";
import { withBase } from "@/lib/base-path";
import { useStore } from "@/hooks/useStore";
import { bookById } from "@/lib/kids-learn";
import {
  HERO_BOOK_IDS,
  inGroup,
  loadSahaba,
  quizVisible,
  sahabaQuizStore,
  type SahabaCatalog,
  type SahabaItem,
} from "@/lib/sahaba";
import { QuizBox, Styles } from "./SahabaView";

const STR = {
  ar: {
    books: "الكتب",
    quiz: "الاختبار",
    cards: "البطاقات",
    soon: "الأسئلة قيد المراجعة وتظهر قريبًا.",
    locked: "أجب الأسئلة الثلاثة صح لتفوز بالبطاقة",
    back: "رجوع",
    stars: (n: string, total: string) => `جمعت ${n} نجمة من ${total}`,
    cardsNote: (n: string, total: string) =>
      `فزت بـ${n} من ${total} بطاقات. كل بطاقة تفوز بها لما تجيب أسئلة الصحابي الثلاثة صح.`,
    pages: (n: string) => `${n} صفحة`,
  },
  en: {
    books: "Books",
    quiz: "Quiz",
    cards: "Cards",
    soon: "The questions are being reviewed and will appear soon.",
    locked: "Answer all three right to win the card",
    back: "Back",
    stars: (n: string, total: string) => `You have ${n} of ${total} stars`,
    cardsNote: (n: string, total: string) =>
      `You won ${n} of ${total} cards. Win a card by answering all three questions about that Companion.`,
    pages: (n: string) => `${n} pages`,
  },
};
const MAX_STARS = 3;
const STAR_SLOTS = Array.from({ length: MAX_STARS }, (_, i) => i);
type Tab = "books" | "quiz" | "cards";
const TABS: readonly Tab[] = ["books", "quiz", "cards"];

function Stars({ n }: { n: number }) {
  return (
    <span aria-label={`${n}/${MAX_STARS}`}>
      {STAR_SLOTS.map((k) => (
        <span key={k} className={k < n ? "sh-star" : "sh-star sh-off"}>
          ★
        </span>
      ))}
    </span>
  );
}

/** «ركن الأبطال» in «علّم طفلك» (owner 2026-11-29): picture books, a quiz with stars, the Companions' cards. */
export function KidsHeroes({ locale }: { locale: Locale }) {
  const s = locale === "ar" ? STR.ar : STR.en;
  const n = (v: number): string => localizeDigits(v, locale);
  const [tab, setTab] = useState<Tab>("books");
  const [cat, setCat] = useState<SahabaCatalog | null>(null);
  const [playing, setPlaying] = useState<SahabaItem | null>(null);
  const best = useStore(sahabaQuizStore);
  useEffect(() => {
    const load = async (): Promise<void> => {
      try {
        setCat(await loadSahaba());
      } catch {
        /* the quiz and cards tabs stay empty */
      }
    };
    void load();
  }, []);
  const quizItems = cat
    ? [...inGroup(cat, "ten"), ...inGroup(cat, "sunnah")].filter((x) => quizVisible(x.quiz))
    : [];
  const ten = cat ? inGroup(cat, "ten").filter((x) => quizVisible(x.quiz)) : [];
  const stars = quizItems.reduce((a, x) => a + (best[x.id] ?? 0), 0);
  const won = ten.filter((x) => (best[x.id] ?? 0) >= MAX_STARS).length;
  const label: Record<Tab, string> = { books: s.books, quiz: s.quiz, cards: s.cards };

  if (playing && quizVisible(playing.quiz)) {
    return (
      <>
        <Styles />
        <button
          type="button"
          className="btn btn-sm"
          data-testid="heroes-back"
          onClick={() => setPlaying(null)}
        >
          {s.back}
        </button>
        <h2>{playing.ar}</h2>
        <QuizBox locale={locale} id={playing.id} quiz={playing.quiz} />
      </>
    );
  }
  return (
    <>
      <Styles />
      <div className="row sh-gap" role="tablist">
        {TABS.map((x) => (
          <button
            key={x}
            type="button"
            role="tab"
            aria-selected={tab === x}
            className={tab === x ? "btn btn-sm btn-primary" : "btn btn-sm"}
            data-testid={`heroes-tab-${x}`}
            onClick={() => setTab(x)}
          >
            {label[x]}
          </button>
        ))}
      </div>
      {tab === "books" ? (
        <ul className="kl-shelf sh-mt" data-testid="heroes-books">
          {HERO_BOOK_IDS.map((id) => bookById(id))
            .filter((b) => b !== undefined)
            .map((b) => (
              <li key={b.id}>
                <Link
                  className="kl-book"
                  href={href(locale, `kids/books/${b.id}`)}
                  data-testid={`heroes-book-${b.id}`}
                >
                  {/* eslint-disable-next-line @next/next/no-img-element -- static export: no image optimiser */}
                  <img src={withBase(`/kids/covers/${b.id}.webp`)} alt="" loading="lazy" />
                  <span>{b.title}</span>
                  <span className="muted small">{s.pages(n(b.pages))}</span>
                </Link>
              </li>
            ))}
        </ul>
      ) : null}
      {tab === "quiz" ? (
        <div data-testid="heroes-quiz">
          <p className="sh-mt">
            <span className="sh-star">★</span>{" "}
            <strong data-testid="heroes-stars">{s.stars(n(stars), n(quizItems.length * MAX_STARS))}</strong>
          </p>
          {quizItems.length ? null : <p className="muted">{s.soon}</p>}
          <ul className="sh-list">
            {quizItems.map((x) => (
              <li key={x.id}>
                <button
                  type="button"
                  className="sh-item"
                  data-testid={`heroes-quiz-${x.id}`}
                  onClick={() => setPlaying(x)}
                >
                  <span className="tile-text">
                    <strong>{x.ar}</strong>
                  </span>
                  <Stars n={best[x.id] ?? 0} />
                </button>
              </li>
            ))}
          </ul>
        </div>
      ) : null}
      {tab === "cards" ? (
        <div data-testid="heroes-cards">
          <p className="sh-mt">{s.cardsNote(n(won), n(ten.length))}</p>
          <div className="sh-cards">
            {ten.map((x) =>
              (best[x.id] ?? 0) >= MAX_STARS ? (
                <div key={x.id} className="sh-card sh-card-won" data-testid={`heroes-card-${x.id}`}>
                  <span className="sh-star">★</span>
                  <strong>{x.ar}</strong>
                  {x.sub ? <small>{x.sub}</small> : null}
                  <p>{x.quiz?.items[0]?.proof}</p>
                </div>
              ) : (
                <div key={x.id} className="sh-card sh-card-locked" data-testid={`heroes-locked-${x.id}`}>
                  <strong>؟</strong>
                  <strong>{x.ar}</strong>
                  <Stars n={best[x.id] ?? 0} />
                  <small>{s.locked}</small>
                </div>
              ),
            )}
          </div>
        </div>
      ) : null}
    </>
  );
}
