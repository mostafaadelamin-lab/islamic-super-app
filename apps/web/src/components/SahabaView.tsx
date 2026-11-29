"use client";
import { useEffect, useMemo, useState, type ReactNode } from "react";
import Link from "next/link";
import { type Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { normalizeArabic } from "@/lib/search";
import { href } from "@/lib/locale-path";
import { useStore } from "@/hooks/useStore";
import { closeHashLayer, pushLayer, setRootBack } from "@/lib/back-nav";
import { loadLessons, rememberPosition, setDone, type LessonCatalog } from "@/lib/lessons";
import {
  byId,
  inGroup,
  loadSahaba,
  MARKER,
  ofDay,
  plain,
  quizVisible,
  sahabaQuizStore,
  sahabaReadStore,
  sahabaSavedStore,
  setQuizScore,
  setRead,
  toggleSaved,
  type Quiz,
  type SahabaCatalog,
  type SahabaItem,
  type SahabaStory,
  type SunnahStory,
} from "@/lib/sahaba";
import { Icon, type IconName } from "./Icon";
import { NowPlaying, PlayerSlot, type Track } from "./RecitationLibrary";
import { SAHABA_CSS } from "./sahaba-css";
import { sahabaStr } from "./sahaba-strings";

const DOOR_ICONS: Record<string, IconName> = {
  ten: "star",
  sahaba: "people",
  women: "people",
  tabiin: "book",
  prophets: "crown",
  seerah: "openBook",
  sunnah: "hisn",
};
const groupTitle = (g: { ar: string; en: string } | undefined, ar: boolean): string | undefined =>
  g && (ar ? g.ar : g.en);
const doorIcon = (g: string): IconName => DOOR_ICONS[g] ?? "book";
const norm = (s: string): string => normalizeArabic(s.toLowerCase());
/** Short lines ending in ":" or in [brackets] are the book's own sub-headings. */
const HEADING_MAX = 60;
const STAR_LINE = "* * *";
/** Paragraphs shared with a link to the story. */
const SHARE_PARAS = 6;
/** Address parts: #g-<door>, #s-<story>, #q-<story> (its quiz). */
const PREFIX = 2;

export function Styles() {
  return <style>{SAHABA_CSS}</style>;
}

/** The three marks of a story: 📖 read, 🎧 listen, ✓ done. */
function Marks({ locale, item, read }: { locale: Locale; item: SahabaItem; read: boolean }) {
  const s = sahabaStr(locale);
  return (
    <span className="sh-marks">
      {item.kind === "prophet" ? null : (
        <span className="sh-b sh-b-read">
          <Icon name="openBook" size={12} /> {s.bRead}
        </span>
      )}
      {item.audio.length ? (
        <span className="sh-b sh-b-audio">
          <Icon name="headphones" size={12} /> {s.bAudio}
        </span>
      ) : null}
      {read ? (
        <span className="sh-b sh-b-done" data-testid={`sh-done-${item.id}`}>
          <Icon name="check" size={12} /> {s.bDone}
        </span>
      ) : null}
    </span>
  );
}

/** Card at the top of «افهم دينك» that opens the section. */
export function SahabaEntryCard({ locale }: { locale: Locale }) {
  const s = sahabaStr(locale);
  return (
    <>
      <Styles />
      <Link className="sh-entry" href={href(locale, "sahaba")} data-testid="sahaba-entry">
        <Icon name="people" size={30} />
        <span className="tile-text">
          <strong>
            {s.title}
            <span className="sh-new">{s.isNew}</span>
          </strong>
          <span className="sh-sub">{s.entrySub}</span>
        </span>
        <Icon name="chevron" />
      </Link>
    </>
  );
}

const minutesOf = (item: SahabaItem): number => (item.kind === "prophet" ? 0 : item.minutes);

/** «قصة اليوم»: on the home page and at the top of the section. */
export function StoryOfDay({
  locale,
  onOpen,
}: {
  locale: Locale;
  onOpen?: (id: string, quiz?: boolean) => void;
}) {
  const s = sahabaStr(locale);
  const [cat, setCat] = useState<SahabaCatalog | null>(null);
  useEffect(() => {
    let live = true;
    const load = async (): Promise<void> => {
      try {
        const c = await loadSahaba();
        if (live) setCat(c);
      } catch {
        /* the card simply stays hidden */
      }
    };
    void load();
    return () => {
      live = false;
    };
  }, []);
  const item = cat ? ofDay(cat, new Date()) : undefined;
  if (!cat || !item) return null;
  const n = (v: number): string => localizeDigits(v, locale);
  const group = cat.groups.find((g) => g.id === item.group);
  const link = (hash: string): string => `${href(locale, "sahaba")}#${hash}`;
  const mins = minutesOf(item);
  const sub = [item.sub ?? "", mins ? s.minutes(n(mins)) : ""].filter(Boolean).join(" · ");
  const open = (quiz: boolean) =>
    onOpen
      ? { onClick: (e: { preventDefault: () => void }) => (e.preventDefault(), onOpen(item.id, quiz)) }
      : {};
  return (
    <>
      <Styles />
      <section className="sh-day" data-testid="sahaba-of-day">
        <span className="sh-kicker">
          {[s.ofDay, groupTitle(group, locale === "ar")].filter(Boolean).join(" · ")}
        </span>
        <h3>{item.ar}</h3>
        {sub ? <span className="sh-sub">{sub}</span> : null}
        <div className="sh-pills">
          <a className="sh-pill" href={link(`s-${item.id}`)} data-testid="of-day-read" {...open(false)}>
            <Icon name="openBook" size={14} /> {s.read}
          </a>
          {item.audio.length ? (
            <a className="sh-pill" href={link(`s-${item.id}`)} data-testid="of-day-listen" {...open(false)}>
              <Icon name="headphones" size={14} /> {s.listen}
            </a>
          ) : null}
          {quizVisible(item.quiz) ? (
            <a className="sh-pill" href={link(`q-${item.id}`)} data-testid="of-day-quiz" {...open(true)}>
              <Icon name="help" size={14} /> {s.quizCount(n(item.quiz.items.length))}
            </a>
          ) : null}
        </div>
      </section>
    </>
  );
}

/** The track of a «استمع» episode: the same key as in «افهم دينك», so its ✓ and place are shared. */
function trackOf(item: SahabaItem, i: number, lessons: LessonCatalog | null): Track | null {
  const a = item.audio[i];
  if (!a) return null;
  const series = lessons ? [...lessons.series, ...lessons.sharawi].find((x) => x.id === a.series) : undefined;
  const e = series?.episodes[a.n - 1];
  return {
    key: `lessons:${a.series}-${a.n}`,
    title: `${item.ar} · ${a.sa} · ${a.t}`,
    url: e?.url ?? a.u,
    live: false,
    skips: e?.skips,
    ...(series?.fx ? { fx: series.fx } : {}),
  };
}

/** «اختبر نفسك»: three questions, each answer with the sentence of the story that holds it. */
export function QuizBox({ locale, id, quiz }: { locale: Locale; id: string; quiz: Quiz }) {
  const s = sahabaStr(locale);
  const n = (v: number): string => localizeDigits(v, locale);
  const [i, setI] = useState(0);
  const [picked, setPicked] = useState<number | null>(null);
  const [score, setScore] = useState(0);
  const total = quiz.items.length;
  if (i >= total) {
    return (
      <div className="sh-read" data-testid="quiz-result" style={{ textAlign: "center" }}>
        <div>
          {quiz.items.map((q, k) => (
            <span key={q.q} className={k < score ? "sh-star" : "sh-star sh-off"}>
              ★
            </span>
          ))}
        </div>
        <p>{s.score(n(score), n(total))}</p>
        <button
          type="button"
          className="btn"
          data-testid="quiz-retry"
          onClick={() => {
            setI(0);
            setPicked(null);
            setScore(0);
          }}
        >
          {s.retry}
        </button>
      </div>
    );
  }
  const q = quiz.items[i]!;
  const cls = (k: number): string => {
    if (picked === null) return "sh-quiz-opt";
    if (k === q.a) return "sh-quiz-opt sh-right";
    return k === picked ? "sh-quiz-opt sh-wrong" : "sh-quiz-opt";
  };
  return (
    <div data-testid="quiz">
      {quiz.review === "approved" ? null : (
        <p className="small" style={{ color: "#9a3b2b" }} data-testid="quiz-pending">
          {s.pending}
        </p>
      )}
      <div className="sh-read">
        <span className="muted small">{s.qOf(n(i + 1), n(total))}</span>
        <h3 data-testid="quiz-question">{q.q}</h3>
        {q.o.map((o, k) => (
          <button
            key={o}
            type="button"
            className={cls(k)}
            data-testid={`quiz-option-${k}`}
            disabled={picked !== null}
            onClick={() => {
              setPicked(k);
              if (k === q.a) setScore((x) => x + 1);
            }}
          >
            {o} {picked !== null && k === q.a ? "✓" : ""}
          </button>
        ))}
        {picked !== null && q.proof ? (
          <p className="sh-proof" data-testid="quiz-proof">
            <strong>{s.proof}</strong> «{q.proof}»
          </p>
        ) : null}
      </div>
      {picked !== null ? (
        <button
          type="button"
          className="btn btn-primary sh-mt"
          data-testid="quiz-next"

          onClick={() => {
            if (i + 1 >= total) setQuizScore(id, score);
            setI(i + 1);
            setPicked(null);
          }}
        >
          {i + 1 < total ? s.next : s.finish}
        </button>
      ) : null}
      <p className="muted small">{s.quizNote}</p>
    </div>
  );
}

/** A paragraph: the word before each {k} marker is dotted-underlined and shows its meaning. */
function Para({
  text,
  notes,
  onWord,
}: {
  text: string;
  notes: Record<string, string>;
  onWord: (w: string, m: string) => void;
}) {
  if (text.trim() === STAR_LINE) return <p className="sh-stars">* * *</p>;
  const heading =
    text.length < HEADING_MAX && (text.startsWith("[") || text.endsWith(":")) && !text.includes("{");
  const quote = text.startsWith('"') && text.endsWith('"');
  const parts: ReactNode[] = [];
  let at = 0;
  Array.from(text.matchAll(MARKER)).forEach((m) => {
    const before = text.slice(at, m.index);
    const ws = Math.max(
      before.lastIndexOf(" "),
      before.lastIndexOf('"'),
      before.lastIndexOf("«"),
      before.lastIndexOf("("),
    );
    const word = before.slice(ws + 1);
    const meaning = notes[m[1] ?? ""];
    parts.push(before.slice(0, ws + 1));
    parts.push(
      meaning && word ? (
        <button key={m.index} type="button" className="sh-word" onClick={() => onWord(word, meaning)}>
          {word}
        </button>
      ) : (
        word
      ),
    );
    at = (m.index ?? 0) + m[0].length;
  });
  parts.push(text.slice(at));
  const cls = [heading ? "sh-head" : "", quote ? "sh-quote" : ""].filter(Boolean).join(" ");
  return <p className={cls || undefined}>{parts}</p>;
}

function StoryPage({
  locale,
  cat,
  item,
  list,
  startQuiz,
  lessons,
  onOpen,
  onBack,
  backLabel,
}: {
  locale: Locale;
  cat: SahabaCatalog;
  item: SahabaItem;
  list: SahabaItem[];
  startQuiz: boolean;
  lessons: LessonCatalog | null;
  onOpen: (id: string) => void;
  onBack: () => void;
  backLabel: string;
}) {
  const s = sahabaStr(locale);
  const n = (v: number): string => localizeDigits(v, locale);
  const read = useStore(sahabaReadStore);
  const saved = useStore(sahabaSavedStore);
  const hasQuiz = quizVisible(item.quiz);
  const [quiz, setQuiz] = useState(startQuiz && hasQuiz);
  const [track, setTrack] = useState<Track | null>(null);
  const [slot, setSlot] = useState<HTMLElement | null>(null);
  const [meaning, setMeaning] = useState<[string, string] | null>(null);
  const isRead = read.includes(item.id);
  const idx = list.findIndex((x) => x.id === item.id);
  const next = idx >= 0 ? list[idx + 1] : undefined;

  // ✓ when the end of the story comes into view.
  useEffect(() => {
    const end = document.getElementById("sh-end");
    if (!end || typeof IntersectionObserver === "undefined") return undefined;
    const io = new IntersectionObserver((es) => {
      if (es.some((e) => e.isIntersecting)) setRead(item.id, true);
    });
    io.observe(end);
    return () => io.disconnect();
  }, [item.id, quiz]);

  const sourceLine = (st: SahabaStory): string => {
    const b = cat.books[st.book];
    const where = [st.vol ? s.vol(n(Number(st.vol))) : "", st.page ? s.page(n(st.page)) : ""]
      .filter(Boolean)
      .join(" · ");
    return b ? [`«${b.ar}»`, b.author, where].filter(Boolean).join(" · ") : where;
  };
  const sourceRow = (line: string) => (
    <div className="sh-source">
      <Icon name="book" size={16} />
      <span data-testid="sahaba-source-line">{line}</span>
      <a href={href(locale, "about")} data-testid="sahaba-source">
        {s.source}
      </a>
    </div>
  );
  const paras = (st: SahabaStory): { t: string }[] => {
    const first = st.paras[0]?.t ?? "";
    const skipTitle = !first.includes("{") && norm(first).startsWith(norm(st.ar).split(" ")[0] ?? "");
    return skipTitle ? st.paras.slice(1) : st.paras;
  };
  const body = (it: SahabaItem): ReactNode => {
    if (it.kind === "story") {
      return (
        <>
          {paras(it).map((p, k) => (
            <Para key={k} text={p.t} notes={it.notes} onWord={(w, m) => setMeaning([w, m])} />
          ))}
          {Object.keys(it.notes).length ? <p className="muted small">{s.meaningsHint}</p> : null}
          {meaning ? (
            <div className="sh-meaning" data-testid="sahaba-meaning" role="status">
              <span className="muted small">{s.meaningTitle}</span>
              <div>
                <strong>{meaning[0]}</strong>: {meaning[1]}
              </div>
            </div>
          ) : null}
          {sourceRow(sourceLine(it))}
        </>
      );
    }
    if (it.kind === "sunnah")
      return <SunnahBody locale={locale} it={it} source={sourceRow(s.sunnahSource)} />;
    return null;
  };
  const shareText = (): string =>
    item.kind === "story"
      ? `${item.ar}\n\n${item.paras
          .slice(0, SHARE_PARAS)
          .map((p) => plain(p.t))
          .join("\n")}…`
      : item.ar;

  return (
    <>
      <div className="row" style={{ justifyContent: "space-between" }}>
        <button type="button" className="btn btn-sm" data-testid="sahaba-back" onClick={onBack}>
          <Icon name="back" /> {backLabel}
        </button>
        <span className="row sh-gap">
          <button
            type="button"
            className={saved.includes(item.id) ? "btn btn-sm btn-primary" : "btn btn-sm"}
            aria-pressed={saved.includes(item.id)}
            aria-label={s.save}
            title={s.save}
            data-testid="sahaba-save"
            onClick={() => toggleSaved(item.id)}
          >
            <Icon name="bookmark" />
          </button>
          {typeof navigator !== "undefined" && "share" in navigator ? (
            <button
              type="button"
              className="btn btn-sm"
              data-testid="sahaba-share"
              onClick={() =>
                void navigator.share({ title: item.ar, text: shareText(), url: window.location.href })
              }
            >
              <Icon name="share" />
            </button>
          ) : null}
        </span>
      </div>
      {item.audio.length ? (
        <div className="sh-listen" data-testid="sahaba-listen">
          {item.audio.map((a, k) => {
            const tr = trackOf(item, k, lessons);
            const on = track !== null && tr !== null && track.key === tr.key;
            return (
              <div key={`${a.series}-${a.n}`}>
                <div className="sh-listen-row">
                  <button
                    type="button"
                    className="sh-play"
                    aria-label={s.listen}
                    data-testid={`sahaba-listen-${k}`}
                    onClick={() => setTrack(on ? null : tr)}
                  >
                    <Icon name={on ? "pause" : "play"} />
                  </button>
                  <span className="tile-text">
                    <strong>
                      {s.listen}: {a.by}
                    </strong>
                    <span className="muted small">{s.from(a.sa, a.t)}</span>
                  </span>
                </div>
                {on ? <PlayerSlot onSlot={setSlot} /> : null}
              </div>
            );
          })}
          {track ? (
            <NowPlaying
              locale={locale}
              track={track}
              onTrack={setTrack}
              onClose={() => setTrack(null)}
              slot={slot}
              onTime={(tr, sec) => rememberPosition(tr.key.slice("lessons:".length), sec)}
              onEnded={(tr) => setDone(tr.key.slice("lessons:".length), true)}
            />
          ) : null}
        </div>
      ) : null}
      {item.kind === "prophet" ? (
        <Link
          className="sh-item"
          href={href(locale, `stories/${item.story}`)}
          data-testid="prophet-verses"
          onClick={() => setRead(item.id, true)}
        >
          <Icon name="quran" />
          <span className="tile-text">
            <strong>{s.verses}</strong>
          </span>
          <Icon name="chevron" />
        </Link>
      ) : null}
      {hasQuiz ? (
        <div className="sh-tabs" role="group">
          <button
            type="button"
            className={quiz ? "btn btn-sm" : "btn btn-sm btn-primary"}
            aria-pressed={!quiz}
            onClick={() => setQuiz(false)}
          >
            {s.story}
          </button>
          <button
            type="button"
            className={quiz ? "btn btn-sm btn-primary" : "btn btn-sm"}
            aria-pressed={quiz}
            data-testid="sahaba-tab-quiz"
            onClick={() => setQuiz(true)}
          >
            {s.quiz}
          </button>
        </div>
      ) : null}
      {quiz && item.quiz ? (
        <QuizBox locale={locale} id={item.id} quiz={item.quiz} />
      ) : (
        <>
          {item.kind === "prophet" ? null : (
            <article className="sh-read" data-testid="sahaba-read">
              <h2>{item.ar}</h2>
              {body(item)}
            </article>
          )}
          <div id="sh-end" className="row sh-mt">
            <button
              type="button"
              className={isRead ? "btn btn-sm btn-primary" : "btn btn-sm"}
              aria-pressed={isRead}
              data-testid="sahaba-done"
              onClick={() => setRead(item.id, !isRead)}
            >
              <Icon name="check" /> {isRead ? s.bDone : s.markRead}
            </button>
          </div>
          {next ? (
            <button
              type="button"
              className="sh-item sh-mt"
              data-testid="sahaba-next"
              onClick={() => onOpen(next.id)}
            >
              <Icon name={doorIcon(next.group)} />
              <span className="tile-text">
                <strong>{s.nextStory(next.ar)}</strong>
                {next.sub ? <span className="muted small">{next.sub}</span> : null}
              </span>
              <Icon name="chevron" />
            </button>
          ) : null}
        </>
      )}
    </>
  );
}

function SunnahBody({ locale, it, source }: { locale: Locale; it: SunnahStory; source: ReactNode }) {
  const s = sahabaStr(locale);
  return (
    <>
      <div className="sh-hadith" data-testid="sunnah-hadith">
        {it.hadith}
      </div>
      <p className="muted small">
        {it.attribution} · {it.grade}
      </p>
      <h3>{s.explain}</h3>
      {it.explanation
        .split("\n")
        .filter((p) => p.trim())
        .map((p) => (
          <p key={p}>{p.trim()}</p>
        ))}
      {source}
    </>
  );
}

function ItemRow({
  locale,
  item,
  num,
  read,
  onOpen,
}: {
  locale: Locale;
  item: SahabaItem;
  num?: number;
  read: boolean;
  onOpen: (id: string) => void;
}) {
  const badge =
    num === undefined ? (
      <Icon name={read ? "check" : doorIcon(item.group)} size={18} />
    ) : (
      localizeDigits(num, locale)
    );
  return (
    <li>
      <button
        type="button"
        className="sh-item"
        data-testid={`sahaba-item-${item.id}`}
        onClick={() => onOpen(item.id)}
      >
        <span className={read ? "sh-num sh-done" : "sh-num"}>{badge}</span>
        <span className="tile-text">
          <strong>{item.ar}</strong>
          {item.sub ? <span className="muted small">{item.sub}</span> : null}
          <Marks locale={locale} item={item} read={read} />
        </span>
        <Icon name="chevron" size={18} />
      </button>
    </li>
  );
}

type View = { kind: "hub" } | { kind: "group"; id: string } | { kind: "story"; id: string; quiz: boolean };

const viewOf = (hash: string): View => {
  if (hash.startsWith("g-")) return { kind: "group", id: hash.slice(PREFIX) };
  if (hash.startsWith("s-")) return { kind: "story", id: hash.slice(PREFIX), quiz: false };
  if (hash.startsWith("q-")) return { kind: "story", id: hash.slice(PREFIX), quiz: true };
  return { kind: "hub" };
};

/** «الصحابة والقصص»: «قصة اليوم», seven doors, lists with marks, reading with «استمع» and «اختبر نفسك». */
export function SahabaView({ locale }: { locale: Locale }) {
  const s = sahabaStr(locale);
  const ar = locale === "ar";
  const n = (v: number): string => localizeDigits(v, locale);
  const [cat, setCat] = useState<SahabaCatalog | null>(null);
  const [lessons, setLessons] = useState<LessonCatalog | null>(null);
  const [failed, setFailed] = useState(false);
  const [view, setView] = useState<View>({ kind: "hub" });
  const [query, setQuery] = useState("");
  const read = useStore(sahabaReadStore);
  const saved = useStore(sahabaSavedStore);
  useStore(sahabaQuizStore);

  useEffect(() => {
    const load = async (): Promise<void> => {
      try {
        setCat(await loadSahaba());
      } catch {
        setFailed(true);
      }
      try {
        setLessons(await loadLessons());
      } catch {
        /* «استمع» then plays the episode's own address */
      }
    };
    void load();
  }, []);
  useEffect(() => {
    const sync = (): void => setView(viewOf(decodeURIComponent(window.location.hash.slice(1))));
    sync();
    window.addEventListener("hashchange", sync);
    window.addEventListener("popstate", sync);
    setRootBack(() => closeHashLayer("sahaba"));
    return () => {
      window.removeEventListener("hashchange", sync);
      window.removeEventListener("popstate", sync);
      setRootBack(null);
    };
  }, []);

  const results = useMemo(() => {
    if (!cat || view.kind !== "group") return [];
    const q = norm(query.trim());
    const all = inGroup(cat, view.id);
    return q ? all.filter((x) => norm(x.ar).includes(q) || norm(x.sub ?? "").includes(q)) : all;
  }, [cat, view, query]);

  if (failed) return <p className="alert alert-error">{s.loadError}</p>;
  if (!cat) return <p className="muted">{s.loading}</p>;

  const go = (hash: string | null): void => {
    if (hash) pushLayer("sahaba", `#${hash}`);
    else closeHashLayer("sahaba");
    setView(viewOf(hash ?? ""));
    window.scrollTo?.({ top: 0 });
  };
  const openStory = (id: string, quiz = false): void => go(`${quiz ? "q" : "s"}-${id}`);

  if (view.kind === "story") {
    const item = byId(cat, view.id);
    if (item) {
      const group = cat.groups.find((g) => g.id === item.group);
      return (
        <>
          <Styles />
          <StoryPage
            key={item.id}
            locale={locale}
            cat={cat}
            item={item}
            list={inGroup(cat, item.group)}
            startQuiz={view.quiz}
            lessons={lessons}
            onOpen={(id) => {
              window.history.replaceState(window.history.state, "", `#s-${id}`);
              setView({ kind: "story", id, quiz: false });
              window.scrollTo?.({ top: 0 });
            }}
            onBack={() => go(null)}
            backLabel={groupTitle(group, ar) ?? s.back}
          />
        </>
      );
    }
  }

  if (view.kind === "group") {
    const g = cat.groups.find((x) => x.id === view.id);
    const note = s.notes[view.id];
    return (
      <>
        <Styles />
        <button type="button" className="btn btn-sm" data-testid="sahaba-back" onClick={() => go(null)}>
          <Icon name="back" /> {s.title}
        </button>
        <h2>{groupTitle(g, ar) ?? ""}</h2>
        <input
          className="input"
          type="search"
          placeholder={s.search}
          aria-label={s.search}
          value={query}
          data-testid="sahaba-search"
          onChange={(e) => setQuery(e.target.value)}
        />
        <p className="row small sh-gap">
          <span className="muted">{s.marks}</span>
          <span className="sh-b sh-b-read">{s.bRead}</span>
          <span className="sh-b sh-b-audio">{s.bAudio}</span>
          <span className="sh-b sh-b-done">{s.bDone}</span>
        </p>
        {note ? <p className="muted small">{note}</p> : null}
        {view.id === "ten" && cat.tenHadith && !query ? (
          <div className="sh-hadith-ten" data-testid="sahaba-ten-hadith">
            {cat.tenHadith.text}
            <p className="muted small">{cat.tenHadith.source}</p>
          </div>
        ) : null}
        {results.length ? null : <p className="muted">{s.none}</p>}
        <ul className="sh-list sh-mt" data-testid="sahaba-list">
          {results.map((x, k) => (
            <ItemRow
              key={x.id}
              locale={locale}
              item={x}
              num={view.id === "ten" && !query ? k + 1 : undefined}
              read={read.includes(x.id)}
              onOpen={(id) => openStory(id)}
            />
          ))}
        </ul>
      </>
    );
  }

  const savedItems = saved.map((id) => byId(cat, id)).filter((x): x is SahabaItem => Boolean(x));
  const door = (id: string, wide = false) => {
    const g = cat.groups.find((x) => x.id === id);
    if (!g) return null;
    const items = inGroup(cat, id);
    const audio = items.filter((x) => x.audio.length).length;
    const done = items.filter((x) => read.includes(x.id)).length;
    return (
      <button
        key={id}
        type="button"
        className={wide ? "sh-door sh-door-wide" : "sh-door"}
        data-testid={`sahaba-door-${id}`}
        onClick={() => go(`g-${id}`)}
      >
        <span className="sh-ico">
          <Icon name={doorIcon(id)} />
        </span>
        <span className="tile-text">
          <strong>{ar ? g.ar : g.en}</strong>
          <span className="muted small">
            {[s.count(n(items.length)), audio ? s.audioCount(n(audio)) : "", done ? s.readCount(n(done)) : ""]
              .filter(Boolean)
              .join(" · ")}
          </span>
        </span>
      </button>
    );
  };
  return (
    <>
      <Styles />
      <p className="muted">{s.intro}</p>
      <StoryOfDay locale={locale} onOpen={openStory} />
      <div className="sh-doors" data-testid="sahaba-doors">
        {cat.groups.filter((g) => g.id !== "sunnah").map((g) => door(g.id))}
        {door("sunnah", true)}
      </div>
      {savedItems.length ? (
        <>
          <h2 className="section-title">{s.saved}</h2>
          <ul className="sh-list">
            {savedItems.map((x) => (
              <ItemRow
                key={x.id}
                locale={locale}
                item={x}
                read={read.includes(x.id)}
                onOpen={(id) => openStory(id)}
              />
            ))}
          </ul>
        </>
      ) : null}
      <p className="muted small sh-mt">{s.sources}</p>
    </>
  );
}
