"use client";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { minutes, STORY_VIDEOS, type Episode, type Series } from "@/lib/stories";
import { embedVideoUrl } from "@/lib/videos";
import { pauseOthers } from "@/lib/audio-focus";
import { claimMediaSession, mediaSessionState } from "@/lib/element-media-session";
import { Icon } from "./Icon";
import { LockPlayer } from "./LockPlayer";
import { SaveAudioButton } from "./SaveAudioButton";
import { storySavedStore } from "@/lib/audio-offline";

const POS_KEY = "rattil.storyPos";

function readPositions(): Record<string, number> {
  try {
    const v = JSON.parse(localStorage.getItem(POS_KEY) ?? "{}") as unknown;
    return typeof v === "object" && v !== null ? (v as Record<string, number>) : {};
  } catch {
    return {};
  }
}
function savePosition(key: string, sec: number): void {
  try {
    const all = readPositions();
    if (sec > 5) all[key] = Math.floor(sec);
    else delete all[key];
    localStorage.setItem(POS_KEY, JSON.stringify(all));
  } catch {
    /* storage unavailable: resume is a convenience only */
  }
}

/** An audio-only narrated series: episode list and one native audio player (seek, resume, sleep timer). */
export function SeriesPlayer({
  locale,
  series,
  hideSource = false,
}: {
  locale: Locale;
  series: Series;
  /** No source line (the ruqyah pages name the reciter in the title). */
  hideSource?: boolean;
}) {
  const episodes = series.episodes;
  const [current, setCurrent] = useState<Episode | null>(null);
  const [error, setError] = useState(false);
  const [video, setVideo] = useState<string | null>(null);
  const audioRef = useRef<HTMLAudioElement>(null);
  const lastSave = useRef(0);
  const [playing, setPlaying] = useState(false);
  const [position, setPosition] = useState(0);
  const [duration, setDuration] = useState(0);
  const L = (x: { ar: string; en: string }): string => (locale === "ar" ? x.ar : x.en);
  const posKey = (e: Episode): string => `${series.id}/${e.id}`;

  useEffect(() => {
    const el = audioRef.current;
    if (!el || !current) return;
    setError(false);
    setPosition(0);
    setDuration(current.durationSec ?? 0);
    const resumeAt = readPositions()[posKey(current)];
    const onMeta = (): void => {
      if (resumeAt && resumeAt < (el.duration || Infinity) - 10) el.currentTime = resumeAt;
    };
    el.addEventListener("loadedmetadata", onMeta, { once: true });
    void el.play().catch(() => undefined); // the user pressed play; a refusal leaves the native controls
    return () => el.removeEventListener("loadedmetadata", onMeta);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [current?.id]);

  return (
    <section
      className="card series"
      aria-labelledby={`series-${series.id}`}
      data-testid={`series-${series.id}`}
    >
      <h2 className="card-title" id={`series-${series.id}`}>
        <Icon name="headphones" /> {L(series.title)} — {L(series.narrator)}
      </h2>
      {episodes.length === 0 ? (
        <p className="muted" data-testid="series-hidden">
          {t(locale, "stories.seriesHidden", { title: L(series.title), narrator: L(series.narrator) })}
        </p>
      ) : (
        <>
          <p className="muted small">
            {t(locale, "stories.episodes", { count: localizeDigits(episodes.length, locale) })} ·{" "}
            {t(locale, "stories.offlineNote")}
          </p>
          {current ? (
            // One hidden element plays; its player sits under the episode playing (owner 2026-11-22).
            <audio
              ref={audioRef}
              src={current.url}
              hidden
              preload="metadata"
              data-testid="series-audio"
              onTimeUpdate={(e) => {
                setPosition(e.currentTarget.currentTime);
                const now = Date.now();
                if (now - lastSave.current < 5000) return;
                lastSave.current = now;
                savePosition(posKey(current), e.currentTarget.currentTime);
              }}
              onDurationChange={(e) => {
                const d = e.currentTarget.duration;
                if (Number.isFinite(d) && d > 0) setDuration(d);
              }}
              onPause={(e) => {
                setPlaying(false);
                savePosition(posKey(current), e.currentTarget.currentTime);
                mediaSessionState(false);
              }}
              onEnded={() => savePosition(posKey(current), 0)}
              onPlay={(e) => {
                setError(false);
                setPlaying(true);
                pauseOthers(e.currentTarget); // one sound at a time
                claimMediaSession(e.currentTarget, { title: L(current.title), artist: L(series.narrator) });
                mediaSessionState(true);
              }}
              onError={() => setError(true)}
            />
          ) : null}
          {video ? (
            <div className="series-video" data-testid="series-video">
              <div className="series-video-frame">
                <iframe
                  src={embedVideoUrl(video)}
                  title={`${t(locale, "stories.watchVideo")} — ${t(locale, "stories.videoBy")}`}
                  allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
                  allowFullScreen
                  loading="lazy"
                />
              </div>
              <p className="row">
                <span className="muted small">{t(locale, "stories.videoBy")}</span>
                <button
                  type="button"
                  className="btn btn-sm"
                  onClick={() => setVideo(null)}
                  data-testid="series-video-close"
                >
                  {t(locale, "common.close")}
                </button>
              </p>
            </div>
          ) : null}
          <p className="muted small">{t(locale, "stories.howTo")}</p>
          <ol className="episode-list">
            {episodes.map((e) => {
              const m = minutes(e.durationSec);
              const on = current?.id === e.id;
              return (
                <li key={e.id} data-episode={e.id} aria-current={on ? "true" : undefined}>
                  <button
                    type="button"
                    className="episode"
                    data-testid={`episode-${e.id}`}
                    onClick={() => setCurrent(e)}
                    aria-pressed={on}
                  >
                    <Icon name={on ? "pause" : "play"} />
                    <span className="tile-text">
                      <strong>{L(e.title)}</strong>
                      <span className="muted small">
                        {m ? t(locale, "stories.minutes", { n: localizeDigits(m, locale) }) : null}
                      </span>
                    </span>
                  </button>
                  {STORY_VIDEOS[e.id] ? (
                    <button
                      type="button"
                      className="btn btn-sm episode-video"
                      data-testid={`episode-video-${e.id}`}
                      aria-pressed={video === STORY_VIDEOS[e.id]}
                      onClick={() => {
                        audioRef.current?.pause();
                        pauseOthers(null); // the video plays alone
                        setVideo(STORY_VIDEOS[e.id]!);
                      }}
                    >
                      <Icon name="play" size={16} /> {t(locale, "stories.watchVideo")}
                    </button>
                  ) : null}
                  <SaveAudioButton
                    locale={locale}
                    store={storySavedStore}
                    url={e.url}
                    testId={`episode-save-${e.id}`}
                  />
                  {on && current ? (
                    <div className="nasheed-slot" data-testid="series-now">
                      <LockPlayer
                        locale={locale}
                        id="series"
                        closeId="series-close"
                        title={L(current.title)}
                        subtitle={L(series.narrator)}
                        position={position}
                        duration={duration}
                        playing={playing}
                        error={error ? t(locale, "stories.episodeError") : null}
                        onToggle={() => {
                          const el = audioRef.current;
                          if (!el) return;
                          if (el.paused) void Promise.resolve(el.play()).catch(() => undefined);
                          else el.pause();
                        }}
                        onSeek={(v) => {
                          if (audioRef.current) audioRef.current.currentTime = v;
                        }}
                        onClose={() => {
                          audioRef.current?.pause();
                          setCurrent(null);
                        }}
                        sleep
                        extra={
                          current.story ? (
                            <Link className="btn btn-sm" href={href(locale, `stories/${current.story}`)}>
                              {t(locale, "stories.readVerses")}
                            </Link>
                          ) : null
                        }
                      />
                    </div>
                  ) : null}
                </li>
              );
            })}
          </ol>
        </>
      )}
      {hideSource ? null : (
        <p className="muted small">
          {t(locale, "stories.seriesSource", { source: series.source, licence: series.licence })}
        </p>
      )}
    </section>
  );
}
