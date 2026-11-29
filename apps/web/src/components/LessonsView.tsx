"use client";
import { useEffect, useMemo, useRef, useState, type CSSProperties, type ReactNode } from "react";
import { t, type Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { offlineSupported } from "@/lib/audio-offline";
import {
  deleteLessonAudio,
  filterSeries,
  lessonTotal,
  listedSeries,
  seriesSeconds,
  SHARAWI_TAFSIR_ID,
  lessonsDoneStore,
  lessonsProgressStore,
  lessonsSavedStore,
  loadLessons,
  rememberPlay,
  rememberPosition,
  saveLessonAudio,
  setDone,
  type LessonCatalog,
  type LessonEpisode,
  type LessonSeries,
  type LessonVideoSeries,
  videosOf,
} from "@/lib/lessons";
import { embedVideoUrl } from "@/lib/videos";
import { normalizeArabic } from "@/lib/search";
import { withBase } from "@/lib/base-path";
import { href } from "@/lib/locale-path";
import { useStore } from "@/hooks/useStore";
import { Icon } from "./Icon";
import { PlayerClose } from "./PlayerClose";
import { NowPlaying, PlayerSlot, type Track } from "./RecitationLibrary";
import { closeHashLayer, pushLayer, setRootBack } from "@/lib/back-nav";
import { SahabaEntryCard } from "./SahabaView";

const norm = (s: string): string => normalizeArabic(s.toLowerCase());

/** Cover colour per topic (deep tones that read well with the gold title); same as the app. */
const TOPIC_COLORS: Record<string, string> = {
  aqeedah: "#1D3A64",
  seerah: "#16433A",
  fiqh: "#2E3D22",
  hadith: "#3B2A12",
  hearts: "#40243A",
  stories: "#25324F",
  quran: "#123B4A",
  family: "#1F4A3A",
  akhlaq: "#4A2A22",
  adab: "#2B2F52",
  muamalat: "#3A3A1A",
  tahara: "#14465A",
  akhira: "#2A1E36",
  podcast: "#5A3A12",
  history: "#3D2F1C",
  fikr: "#233F4F",
  tajweed: "#1E4D3B",
};
/** Strings of the YouTube lessons (owner 2026-11-28, tajweed), kept with this page so an update stays small. */
const VIDEO_STR = {
  ar: {
    video: "فيديو",
    count: (n: string) => `${n} فيديو`,
    watch: "شاهد الدرس بالفيديو",
    note: "دروس منشورة على يوتيوب: تُشاهد هنا وتحتاج إنترنت، وليس لها استماع أو تحميل.",
  },
  en: {
    video: "Video",
    count: (n: string) => `${n} videos`,
    watch: "Watch this lesson on video",
    note: "Lessons published on YouTube: watched here and need internet; no listening or download.",
  },
};
const vstr = (locale: Locale) => (locale === "ar" ? VIDEO_STR.ar : VIDEO_STR.en);

/** A lesson's YouTube video in place (the official embed). */
function LessonYouTube({ id, title }: { id: string; title: string }) {
  return (
    <div className="kids-yt lessons-yt">
      <iframe
        src={embedVideoUrl(id)}
        title={title}
        allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
        allowFullScreen
        referrerPolicy="strict-origin-when-cross-origin"
      />
    </div>
  );
}

/** A video-only series: every lesson in order, each opens its video in place. */
function VideoSeriesPage({
  locale,
  series: v,
  onBack,
  backLabel,
}: {
  locale: Locale;
  series: LessonVideoSeries;
  onBack: () => void;
  backLabel: string;
}) {
  const [open, setOpen] = useState<string | null>(null);
  const ar = locale === "ar";
  const n = (x: number): string => localizeDigits(x, locale);
  const title = ar ? v.ar : v.en;
  return (
    <>
      <button type="button" className="btn btn-sm" data-testid="lessons-back" onClick={onBack}>
        <Icon name="back" /> {backLabel}
      </button>
      <section
        className="lessons-hero"
        style={{ background: `linear-gradient(160deg, ${topicColor(v.topic.id)}, #0A1830)` }}
        data-testid="lessons-video-hero"
      >
        <h2>{title}</h2>
        <p>{ar ? v.sheikh.ar : v.sheikh.en}</p>
        <p className="lessons-meta small">
          {[ar ? v.topic.ar : v.topic.en, vstr(locale).count(n(v.episodes.length))].join(" · ")}
        </p>
      </section>
      <p className="muted small">{vstr(locale).note}</p>
      <ol className="episode-list" data-testid="lessons-videos">
        {v.episodes.map((e) => {
          const on = open === e.id;
          return (
            <li key={e.id} className={on ? "row has-player" : "row"}>
              <button
                type="button"
                className="episode"
                data-testid={`lesson-video-${e.id}`}
                aria-pressed={on}
                onClick={() => setOpen(on ? null : e.id)}
              >
                <Icon name={on ? "pause" : "video"} />
                <span className="tile-text">
                  <strong>{e.title}</strong>
                  {e.seconds ? (
                    <span className="muted small">{lessonDuration(locale, e.seconds)}</span>
                  ) : null}
                </span>
              </button>
              {on ? <LessonYouTube id={e.youtube} title={e.title} /> : null}
              {on ? (
                <PlayerClose
                  locale={locale}
                  testId={`lesson-video-close-${e.id}`}
                  className="btn-sm"
                  onClose={() => setOpen(null)}
                />
              ) : null}
            </li>
          );
        })}
      </ol>
    </>
  );
}
const DEFAULT_COLOR = "#1D3A64";
const SEC_PER_MIN = 60;
const SEC_PER_HOUR = 3600;
/** Longer than this shows hours instead of minutes. */
const HOURS_FROM_MIN = 90;
/** From this many hours the count is rounded to a whole number. */
const WHOLE_HOURS_FROM = 10;
const TENTHS = 10;
/** Save the place in the lesson at most this often (seconds of audio). */
const SAVE_EVERY_SEC = 5;
const PERCENT = 100;

const topicColor = (id: string): string => TOPIC_COLORS[id] ?? DEFAULT_COLOR;
/** «بودكاست» (owner 2026-11-27) says episode / show where the lessons say lesson / series. */
const EPISODE_KEYS = new Set([
  "lessons.count",
  "lessons.lesson",
  "lessons.start",
  "lessons.continue",
  "lessons.continueBtn",
  "lessons.downloadAll",
  "lessons.downloadedAll",
]);
const ek = (key: string, s: { topic: { id: string } }): string =>
  s.topic.id === "podcast" && EPISODE_KEYS.has(key) ? key.replace("lessons.", "podcast.") : key;
const keyOf = (e: LessonEpisode): string => `lessons:${e.id}`;

/** "40 minutes" / "2.5 hours" / "220 hours". */
function lessonDuration(locale: Locale, sec: number): string {
  const n = (v: number): string => localizeDigits(v, locale);
  const m = Math.max(1, Math.round(sec / SEC_PER_MIN));
  if (m < HOURS_FROM_MIN) return t(locale, "lessons.minutes", { n: n(m) });
  const h = sec / SEC_PER_HOUR;
  return t(locale, "lessons.hours", {
    n: n(h >= WHOLE_HOURS_FROM ? Math.round(h) : Math.round(h * TENTHS) / TENTHS),
  });
}

/** Where al-Sha'rawi's tafsir card leads: his section's surah list. */
export const sharawiTafsirHref = (locale: Locale): string => `${href(locale, "sharawi")}#tafsir`;

/**
 * A series as a card in the look of its page's top (title, sheikh, topic · lessons · hours): the parts of
 * «دروس الشيخ الشعراوي» (owner 2026-11-24). The whole card and its button open the part.
 */
export function LessonsHeroCard({
  locale,
  series: s,
  openLabel,
  onOpen,
}: {
  locale: Locale;
  series: LessonSeries;
  openLabel: string;
  onOpen: () => void;
}) {
  const ar = locale === "ar";
  const n = (v: number): string => localizeDigits(v, locale);
  const done = useStore(lessonsDoneStore);
  const heard = s.episodes.filter((e) => done.includes(e.id)).length;
  const total = seriesSeconds(s);
  return (
    <section
      className="lessons-hero lessons-hero-card"
      style={{ background: `linear-gradient(160deg, ${topicColor(s.topic.id)}, #0A1830)` }}
      data-testid={`lessons-hero-${s.id}`}
      onClick={onOpen}
    >
      <h2>{ar ? s.ar : s.en}</h2>
      <p>{ar ? s.sheikh.ar : s.sheikh.en}</p>
      <p className="lessons-meta small">
        {[
          ar ? s.topic.ar : s.topic.en,
          t(locale, ek("lessons.count", s), { n: n(lessonTotal(s)) }),
          total > 0 ? lessonDuration(locale, total) : "",
          heard > 0 ? t(locale, "lessons.heard", { n: n(heard) }) : "",
        ]
          .filter(Boolean)
          .join(" · ")}
      </p>
      <div className="row">
        <button
          type="button"
          className="btn lessons-gold"
          data-testid={`lessons-hero-open-${s.id}`}
          onClick={(e) => {
            e.stopPropagation();
            onOpen();
          }}
        >
          <Icon name={s.episodes.length ? "list" : "openBook"} /> {openLabel}
        </button>
      </div>
    </section>
  );
}

/**
 * «سلاسل الدروس»: series cards (filter by scholars and topic, search), then a series page with every lesson,
 * ✓ for those heard, "continue", download per lesson or the whole series. The player sits under the lesson playing.
 */
export function LessonsView({
  locale,
  loader = loadLessons,
  only,
  fixedTopic,
}: {
  locale: Locale;
  loader?: () => Promise<LessonCatalog>;
  /** One series only (the Sha'rawi section's seerah / prophets' stories): no list, no back button. */
  only?: string;
  /** One topic only, as its own section (owner 2026-11-27: «بودكاست»): no topic chips. */
  fixedTopic?: string;
}) {
  const [data, setData] = useState<LessonCatalog | null>(null);
  const [failed, setFailed] = useState(false);
  const [topic, setTopic] = useState<string | null>(fixedTopic ?? null);
  const [query, setQuery] = useState("");
  const [open, setOpen] = useState<string | null>(null);
  const [track, setTrack] = useState<Track | null>(null);
  const [slot, setSlot] = useState<HTMLElement | null>(null);
  const done = useStore(lessonsDoneStore);
  const progress = useStore(lessonsProgressStore);
  const ar = locale === "ar";
  const n = (v: number): string => localizeDigits(v, locale);

  useEffect(() => {
    const load = async (): Promise<void> => {
      try {
        const d = await loader();
        setData(d);
        // A link to one topic (?topic=tajweed, the home Quran card, owner 2026-11-28) opens with it chosen.
        const want = fixedTopic ? null : new URLSearchParams(window.location.search).get("topic");
        if (want && d.topics.some((x) => x.id === want)) {
          setTopic(want);
          window.scrollTo?.({ top: 0 });
        }
      } catch {
        setFailed(true);
      }
    };
    void load();
  }, [loader, fixedTopic]);
  // The series page is in the address (#series-id), so the back button and links work.
  useEffect(() => {
    if (only) return undefined;
    const read = (): void => setOpen(decodeURIComponent(window.location.hash.slice(1)) || null);
    read();
    window.addEventListener("hashchange", read);
    window.addEventListener("popstate", read);
    // A series opened from a link: «رجوع» shows the list first.
    setRootBack(() => closeHashLayer("lessons"));
    return () => {
      window.removeEventListener("hashchange", read);
      window.removeEventListener("popstate", read);
      setRootBack(null);
    };
  }, [only]);

  const list = useMemo(() => {
    if (!data) return [];
    const q = norm(query.trim());
    return filterSeries(data, null, topic).filter(
      (s) => !q || [s.ar, s.en, s.sheikh.ar, s.sheikh.en, s.topic.ar].some((x) => norm(x).includes(q)),
    );
  }, [data, topic, query]);

  const videos = useMemo(() => {
    if (!data || fixedTopic) return [];
    const q = norm(query.trim());
    return videosOf(data, topic).filter(
      (v) => !q || [v.ar, v.en, v.sheikh.ar, v.sheikh.en, v.topic.ar].some((x) => norm(x).includes(q)),
    );
  }, [data, topic, query, fixedTopic]);

  if (failed) return <p className="alert alert-error">{t(locale, "lessons.loadError")}</p>;
  if (!data) return <p className="muted">{t(locale, "common.loading")}</p>;

  // A series adds a history entry (#id), so «رجوع», this page's back button and the phone's back all
  // return to the list (owner 2026-11-24).
  const go = (id: string | null): void => {
    if (id) pushLayer("lessons", `#${encodeURIComponent(id)}`);
    else closeHashLayer("lessons");
    setOpen(id);
    window.scrollTo?.({ top: 0 });
  };
  const wanted = only ?? open;
  const series = wanted ? [...data.series, ...data.sharawi].find((s) => s.id === wanted) : undefined;
  const heard = (s: LessonSeries): number => s.episodes.filter((e) => done.includes(e.id)).length;
  const duration = (sec: number): string => lessonDuration(locale, sec);
  const player = track ? (
    <NowPlaying
      locale={locale}
      track={track}
      onTrack={(tr) => {
        setTrack(tr);
        const sid = series?.id;
        if (sid) rememberPlay(sid, tr.key.slice("lessons:".length));
      }}
      onClose={() => setTrack(null)}
      slot={slot}
      onTime={(tr, sec) => {
        const id = tr.key.slice("lessons:".length);
        const was = lessonsProgressStore.get().pos[id] ?? 0;
        if (Math.abs(sec - was) >= SAVE_EVERY_SEC) rememberPosition(id, sec);
      }}
      onEnded={(tr) => {
        const id = tr.key.slice("lessons:".length);
        setDone(id, true);
        rememberPosition(id, 0);
      }}
    />
  ) : null;

  const videoSeries = wanted && !only ? data.videos.find((v) => v.id === wanted) : undefined;
  if (videoSeries) {
    return (
      <VideoSeriesPage
        locale={locale}
        series={videoSeries}
        onBack={() => go(null)}
        backLabel={t(locale, "lessons.title")}
      />
    );
  }

  if (series) {
    return (
      <SeriesPage
        locale={locale}
        series={series}
        current={track?.key ?? null}
        done={done}
        lastId={progress.last[series.id] ?? null}
        positions={progress.pos}
        player={player}
        heard={heard(series)}
        duration={duration}
        onSlot={setSlot}
        onBack={only ? undefined : () => go(null)}
        backLabel={t(locale, fixedTopic ? "podcast.title" : "lessons.title")}
        onPlay={(tr) => {
          setTrack(tr);
          rememberPlay(series.id, tr.key.slice("lessons:".length));
        }}
      />
    );
  }

  // The Sha'rawi section asks for one series: never show the whole catalogue in its place.
  if (only) return <p className="alert alert-error">{t(locale, "lessons.loadError")}</p>;

  const lastAny = progress.series
    ? [...data.series, ...data.sharawi].find((s) => s.id === progress.series)
    : undefined;
  const last = fixedTopic && lastAny?.topic.id !== fixedTopic ? undefined : lastAny;
  const shown = fixedTopic ? filterSeries(data, null, fixedTopic) : listedSeries(data);
  const lastEp = last ? last.episodes.find((e) => e.id === progress.last[last.id]) : undefined;
  const chip = (id: string, label: string, on: boolean, tap: () => void) => (
    <button
      key={id}
      type="button"
      className={on ? "btn btn-sm btn-primary" : "btn btn-sm"}
      aria-pressed={on}
      data-testid={id}
      onClick={tap}
    >
      {label}
    </button>
  );
  return (
    <>
      {player}
      {/* Owner 2026-11-29: «الصحابة والقصص» lives inside «افهم دينك». */}
      {fixedTopic ? null : <SahabaEntryCard locale={locale} />}
      <p className="muted" data-testid="lessons-note">
        {fixedTopic
          ? t(locale, "podcast.note", {
              series: n(shown.length),
              episodes: n(shown.reduce((a, s) => a + lessonTotal(s), 0)),
            })
          : t(locale, "lessons.note", {
              series: n(shown.length),
              lessons: n(shown.reduce((a, s) => a + lessonTotal(s), 0)),
            })}
      </p>
      {/* Owner (2026-11-24): every topic visible at once, no scholars' groups row. */}
      {fixedTopic ? null : (
        <div className="row lessons-chips" role="group">
          {chip("lessons-topic-all", t(locale, "lessons.allTopics"), topic === null, () => setTopic(null))}
          {data.topics
            .filter((x) => filterSeries(data, null, x.id).length > 0 || videosOf(data, x.id).length > 0)
            .map((x) =>
              chip(`lessons-topic-${x.id}`, ar ? x.ar : x.en, topic === x.id, () => setTopic(x.id)),
            )}
        </div>
      )}
      <input
        type="search"
        className="input"
        value={query}
        placeholder={t(locale, "lessons.search")}
        aria-label={t(locale, "lessons.search")}
        data-testid="lessons-search"
        onChange={(e) => setQuery(e.target.value)}
      />
      {last && lastEp ? (
        <div className="lessons-continue-row">
          <button
            type="button"
            className="lessons-continue"
            data-testid="lessons-continue"
            onClick={() => go(last.id)}
          >
            <Icon name="playCircle" />
            <span className="tile-text">
              <strong>
                {t(locale, ek("lessons.continue", last), {
                  series: ar ? last.ar : last.en,
                  n: n(lastEp.index),
                })}
              </strong>
              <span className="muted small">{ar ? last.sheikh.ar : last.sheikh.en}</span>
            </span>
          </button>
          {/* A clear ✕ on every playing / continue bar (owner 2026-11-23); the saved places stay. */}
          <PlayerClose
            locale={locale}
            testId="lessons-continue-close"
            className="btn-sm lessons-continue-close"
            onClose={() => lessonsProgressStore.set((p) => ({ ...p, series: null }))}
          />
        </div>
      ) : null}
      {list.length === 0 && videos.length === 0 ? (
        <p className="muted" data-testid="lessons-empty">
          {t(locale, "lessons.noMatch")}
        </p>
      ) : null}
      <ul className="lessons-grid" data-testid="lessons-grid">
        {/* Video-only series (owner 2026-11-28, tajweed) first in their topic. */}
        {videos.map((v) => (
          <li key={v.id}>
            <a
              className="lessons-card"
              href={`#${encodeURIComponent(v.id)}`}
              data-testid={`lessons-video-${v.id}`}
              onClick={(e) => {
                e.preventDefault();
                go(v.id);
              }}
            >
              <span className="lessons-cover" style={{ background: topicColor(v.topic.id) }}>
                <strong>{ar ? v.ar : v.en}</strong>
                <span>{ar ? v.sheikh.ar : v.sheikh.en}</span>
              </span>
              <span className="lessons-card-body">
                <strong className="small">{ar ? v.topic.ar : v.topic.en}</strong>
                <span className="muted small">
                  <Icon name="video" size={14} /> {vstr(locale).video} ·{" "}
                  {vstr(locale).count(n(v.episodes.length))}
                </span>
              </span>
            </a>
          </li>
        ))}
        {list.map((s) => {
          const h = heard(s);
          const total = lessonTotal(s);
          const complete = h >= total;
          const tafsir = s.id === SHARAWI_TAFSIR_ID;
          return (
            <li key={s.id}>
              <a
                className="lessons-card"
                href={tafsir ? withBase(sharawiTafsirHref(locale)) : `#${encodeURIComponent(s.id)}`}
                data-testid={`lessons-series-${s.id}`}
                onClick={(e) => {
                  if (tafsir) return;
                  e.preventDefault();
                  go(s.id);
                }}
              >
                <span className="lessons-cover" style={{ background: topicColor(s.topic.id) }}>
                  <strong>{ar ? s.ar : s.en}</strong>
                  <span>{ar ? s.sheikh.ar : s.sheikh.en}</span>
                </span>
                <span className="lessons-card-body">
                  <strong className="small">{ar ? s.topic.ar : s.topic.en}</strong>
                  <span className="muted small">
                    {[
                      t(locale, ek("lessons.count", s), { n: n(total) }),
                      h > 0 ? t(locale, "lessons.heard", { n: n(h) }) : "",
                    ]
                      .filter(Boolean)
                      .join(" · ")}
                    {complete ? " ✓" : ""}
                  </span>
                  <span className="lessons-bar" aria-hidden="true">
                    <i
                      style={
                        {
                          width: `${total ? (h / total) * PERCENT : 0}%`,
                          background: complete ? "var(--color-success)" : "var(--color-accent)",
                        } as CSSProperties
                      }
                    />
                  </span>
                </span>
              </a>
            </li>
          );
        })}
      </ul>
    </>
  );
}

function SeriesPage({
  locale,
  series: s,
  current,
  done,
  lastId,
  positions,
  player,
  heard,
  duration,
  onSlot,
  onBack,
  backLabel,
  onPlay,
}: {
  locale: Locale;
  series: LessonSeries;
  current: string | null;
  done: string[];
  lastId: string | null;
  positions: Record<string, number>;
  player: ReactNode;
  heard: number;
  duration: (sec: number) => string;
  onSlot: (el: HTMLElement | null) => void;
  onBack?: () => void;
  backLabel?: string;
  onPlay: (t: Track) => void;
}) {
  const ar = locale === "ar";
  const n = (v: number): string => localizeDigits(v, locale);
  const saved = useStore(lessonsSavedStore);
  const [busy, setBusy] = useState<Record<string, "saving" | "error">>({});
  const [bulk, setBulk] = useState<number | null>(null);
  const [bulkFailed, setBulkFailed] = useState(false);
  const [watching, setWatching] = useState<string | null>(null);
  const stop = useRef(false);
  const canSave = typeof window !== "undefined" && offlineSupported();
  const sheikh = ar ? s.sheikh.ar : s.sheikh.en;
  const title = ar ? s.ar : s.en;
  const total = s.episodes.reduce((a, e) => a + e.seconds, 0);
  const savedHere = s.episodes.filter((e) => saved.includes(e.id)).length;
  const allSaved = savedHere >= s.episodes.length;

  // The whole series in order: a lesson goes straight on to the next.
  const tracks: Track[] = [];
  s.episodes.forEach((e) =>
    tracks.push({
      key: keyOf(e),
      title: `${title} · ${t(locale, ek("lessons.lesson", s), { n: n(e.index) })}${e.title ? ` · ${e.title}` : ""}`,
      url: e.url,
      live: false,
      playlist: tracks,
      skips: e.skips,
      fx: s.fx,
    }),
  );
  const play = (e: LessonEpisode): void => {
    const tr = tracks[e.index - 1];
    if (tr) onPlay({ ...tr, start: positions[e.id] ?? 0 });
  };
  const last = lastId ? s.episodes.find((e) => e.id === lastId) : undefined;

  const toggleSave = async (e: LessonEpisode): Promise<void> => {
    if (saved.includes(e.id)) return deleteLessonAudio(e);
    setBusy((b) => ({ ...b, [e.id]: "saving" }));
    try {
      await saveLessonAudio(e);
      setBusy((b) => {
        const rest = { ...b };
        delete rest[e.id];
        return rest;
      });
    } catch {
      setBusy((b) => ({ ...b, [e.id]: "error" }));
    }
  };
  /** One lesson after the other; stops at the first failure or when the listener presses stop. */
  const saveAll = async (): Promise<void> => {
    stop.current = false;
    setBulkFailed(false);
    setBulk(savedHere);
    const todo = s.episodes.filter((e) => !lessonsSavedStore.get().includes(e.id));
    await todo.reduce<Promise<boolean>>(async (ok, e) => {
      if (!(await ok) || stop.current) return false;
      try {
        await saveLessonAudio(e);
        setBulk(s.episodes.filter((x) => lessonsSavedStore.get().includes(x.id)).length);
        return true;
      } catch {
        setBulkFailed(true);
        return false;
      }
    }, Promise.resolve(true));
    setBulk(null);
  };
  let bulkButton: ReactNode = null;
  if (canSave && bulk !== null) {
    bulkButton = (
      <button
        type="button"
        className="btn lessons-ghost"
        data-testid="lessons-download-stop"
        onClick={() => {
          stop.current = true;
        }}
      >
        {t(locale, "lessons.downloading", { done: n(bulk), total: n(s.episodes.length) })} ·{" "}
        {t(locale, "lessons.downloadStop")}
      </button>
    );
  } else if (canSave) {
    bulkButton = (
      <button
        type="button"
        className="btn lessons-ghost"
        data-testid="lessons-download-all"
        disabled={allSaved}
        onClick={() => void saveAll()}
      >
        <Icon name={allSaved ? "check" : "download"} />{" "}
        {t(locale, ek(allSaved ? "lessons.downloadedAll" : "lessons.downloadAll", s))}
      </button>
    );
  }
  const saveLabel = (isSaved: boolean, state: "saving" | "error" | undefined): string => {
    if (isSaved) return t(locale, "sharawi.delete");
    return t(locale, state === "saving" ? "sharawi.saving" : "sharawi.save");
  };

  return (
    <>
      {onBack ? (
        <button type="button" className="btn btn-sm" data-testid="lessons-back" onClick={onBack}>
          <Icon name="back" /> {backLabel}
        </button>
      ) : null}
      <section
        className="lessons-hero"
        style={{ background: `linear-gradient(160deg, ${topicColor(s.topic.id)}, #0A1830)` }}
        data-testid="lessons-hero"
      >
        <h2>{title}</h2>
        <p>{sheikh}</p>
        <p className="lessons-meta small" data-testid="lessons-meta">
          {[
            ar ? s.topic.ar : s.topic.en,
            t(locale, ek("lessons.count", s), { n: n(s.episodes.length) }),
            total > 0 ? duration(total) : "",
            heard > 0 ? t(locale, "lessons.heard", { n: n(heard) }) : "",
            savedHere > 0 ? t(locale, "lessons.saved", { n: n(savedHere) }) : "",
          ]
            .filter(Boolean)
            .join(" · ")}
        </p>
        <div className="row">
          <button
            type="button"
            className="btn lessons-gold"
            data-testid="lessons-continue-btn"
            onClick={() => play(last ?? s.episodes[0]!)}
          >
            <Icon name="play" />{" "}
            {last
              ? t(locale, ek("lessons.continueBtn", s), { n: n(last.index) })
              : t(locale, ek("lessons.start", s))}
          </button>
          {bulkButton}
        </div>
        {bulkFailed ? (
          <p className="small" role="alert">
            {t(locale, "lessons.downloadFailed")}
          </p>
        ) : null}
      </section>
      {player}
      <ol className="episode-list" data-testid="lessons-episodes">
        {s.episodes.map((e) => {
          const on = current === keyOf(e);
          const isDone = done.includes(e.id);
          const isSaved = saved.includes(e.id);
          const state = busy[e.id];
          const sub = [
            e.title ?? "",
            e.seconds ? duration(e.seconds) : "",
            isDone ? t(locale, "lessons.done") : "",
          ]
            .filter(Boolean)
            .join(" · ");
          let icon: "pause" | "checkCircle" | "play" = "play";
          if (on) icon = "pause";
          else if (isDone) icon = "checkCircle";
          return (
            <li key={e.id} aria-current={on ? "true" : undefined} className={on ? "row has-player" : "row"}>
              <button
                type="button"
                className={isDone ? "episode lessons-done" : "episode"}
                data-testid={`lesson-${e.id}`}
                aria-pressed={on}
                onClick={() => play(e)}
              >
                <Icon name={icon} />
                <span className="tile-text">
                  <strong>{t(locale, ek("lessons.lesson", s), { n: n(e.index) })}</strong>
                  {sub ? <span className="muted small">{sub}</span> : null}
                </span>
              </button>
              <button
                type="button"
                className="btn btn-sm lessons-mark"
                data-testid={`lesson-done-${e.id}`}
                aria-pressed={isDone}
                aria-label={t(locale, "lessons.done")}
                title={t(locale, "lessons.done")}
                onClick={() => setDone(e.id, !isDone)}
              >
                <Icon name={isDone ? "checkCircle" : "check"} />
              </button>
              {e.youtube ? (
                <button
                  type="button"
                  className={watching === e.id ? "btn btn-sm btn-primary" : "btn btn-sm"}
                  data-testid={`lesson-watch-${e.id}`}
                  aria-pressed={watching === e.id}
                  aria-label={vstr(locale).watch}
                  title={vstr(locale).watch}
                  onClick={() => setWatching(watching === e.id ? null : e.id)}
                >
                  <Icon name="video" />
                </button>
              ) : null}
              {canSave ? (
                <button
                  type="button"
                  className="btn btn-sm"
                  data-testid={`lesson-save-${e.id}`}
                  disabled={state === "saving"}
                  aria-label={saveLabel(isSaved, state)}
                  title={t(locale, isSaved ? "sharawi.delete" : "sharawi.save")}
                  onClick={() => void toggleSave(e)}
                >
                  <Icon name={isSaved ? "trash" : "download"} />
                  {state === "error" ? " ⚠" : ""}
                </button>
              ) : null}
              {on ? <PlayerSlot onSlot={onSlot} /> : null}
              {watching === e.id && e.youtube ? (
                <LessonYouTube id={e.youtube} title={t(locale, ek("lessons.lesson", s), { n: n(e.index) })} />
              ) : null}
            </li>
          );
        })}
      </ol>
    </>
  );
}
