"use client";
import { useEffect, useRef, useSyncExternalStore, type PointerEvent } from "react";
import { usePathname } from "next/navigation";
import Link from "next/link";
import { href } from "@/lib/locale-path";
import { t, type Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { pageForAyah, surahName } from "@/lib/pages";
import { audioStore, RECITERS, REPEAT_CHOICES, SPEED_CHOICES } from "@/lib/audio";
import { player } from "@/lib/audio-player";
import { playerMinStore } from "@/lib/player-dock";
import { dockSwipe } from "@/lib/reader-dock";
import { useStore } from "@/hooks/useStore";
import { Icon } from "./Icon";
import { PlayerClose } from "./PlayerClose";

const ERROR_KEYS = { offline: "audio.errOffline", network: "audio.errNetwork", blocked: "audio.errBlocked" };

/** Recitation controls, docked above the bottom tab bar while something is queued. */
export function PlayerBar({ locale }: { locale: Locale }) {
  const ps = useSyncExternalStore(player.subscribe, player.get, player.getServer);
  const prefs = useStore(audioStore);
  const barRef = useRef<HTMLElement>(null);
  // Slid down to one thin row (owner 2026-11-30): keep browsing while it plays. Tap the handle, or drag the
  // bar down / up.
  const min = useStore(playerMinStore);
  const dragY = useRef<number | null>(null);
  const swiped = useRef(false);
  // The Mushaf reader (/<locale>/page/<n>/) has its own floating player.
  const inReader = (usePathname() ?? "").split("/").includes("page");
  const shown = ps.status !== "idle" && !inReader;
  // Docked sheets and the page's bottom padding sit above the player: publish its real height (it wraps on
  // narrow phones) as --player-h.
  useEffect(() => {
    const el = barRef.current;
    if (!shown || !el) return;
    const body = document.body;
    const publish = (): void => body.style.setProperty("--player-h", `${Math.ceil(el.offsetHeight)}px`);
    publish();
    const ro = typeof ResizeObserver === "undefined" ? null : new ResizeObserver(publish);
    ro?.observe(el);
    return () => {
      ro?.disconnect();
      body.style.removeProperty("--player-h");
    };
  }, [shown]);
  if (!shown) return null;
  const item = ps.queue[ps.cursor.index];
  const surah = item ? surahName(item.s, locale) : "";
  const label =
    item?.kind === "basmala"
      ? t(locale, "audio.basmala", { surah })
      : t(locale, "quran.ayahRef", { surah, ayah: localizeDigits(item?.a ?? 0, locale) });
  const playing = ps.status === "playing" || ps.status === "loading";
  const setMin = (v: boolean): void => playerMinStore.set(() => v);
  const onDown = (e: PointerEvent<HTMLElement>): void => {
    swiped.current = false;
    // Not while moving a select / checkbox.
    dragY.current = (e.target as Element).closest("select, input") ? null : e.clientY;
  };
  const onUp = (e: PointerEvent<HTMLElement>): void => {
    const start = dragY.current;
    dragY.current = null;
    if (start == null) return;
    const next = dockSwipe(e.clientY - start, min);
    if (next !== null) {
      swiped.current = true;
      setMin(next);
    }
  };
  return (
    <section
      ref={barRef}
      className="player"
      aria-label={t(locale, "audio.player")}
      data-testid="player"
      data-min={min ? "true" : undefined}
      onPointerDown={onDown}
      onPointerUp={onUp}
      onPointerCancel={() => {
        dragY.current = null;
      }}
    >
      <button
        type="button"
        className="player-handle"
        data-testid="player-handle"
        aria-expanded={!min}
        aria-label={t(locale, min ? "audio.expand" : "audio.minimize")}
        title={t(locale, min ? "audio.expand" : "audio.minimize")}
        onClick={() => {
          if (swiped.current) {
            swiped.current = false;
            return;
          }
          setMin(!min);
        }}
      >
        <span className="player-handle-grip" aria-hidden="true" />
        <span className="player-handle-chev" aria-hidden="true">
          <Icon name="chevronDown" size={min ? 22 : 16} />
        </span>
      </button>
      <PlayerClose
        locale={locale}
        onClose={() => player.stop()}
        testId="player-stop"
        className="player-corner-x"
      />
      <div className="player-row">
        <div className="player-now">
          {item ? (
            // Back to the Mushaf at the ayah being recited (owner 2026-11-15: no way back after leaving it).
            <Link
              className="player-open"
              href={`${href(locale, `page/${pageForAyah(item.s, Math.max(item.a, 1))}`)}#a-${item.s}-${Math.max(item.a, 1)}`}
              title={t(locale, "audio.openPage")}
              data-testid="player-open"
            >
              <strong data-testid="player-now">{label}</strong>
              <Icon name="chevron" />
            </Link>
          ) : (
            <strong data-testid="player-now">{label}</strong>
          )}
          <span className="muted small" data-testid="player-status">
            {ps.status === "loading" ? t(locale, "audio.loading") : t(locale, "audio.onlineOnly")}
          </span>
        </div>
        <div className="player-buttons">
          <button
            type="button"
            className="btn btn-icon"
            aria-label={t(locale, "audio.prev")}
            data-testid="player-prev"
            onClick={() => player.step(-1)}
          >
            <Icon name={locale === "ar" ? "next" : "prev"} />
          </button>
          <button
            type="button"
            className="btn btn-icon btn-primary btn-round"
            aria-label={playing ? t(locale, "audio.pause") : t(locale, "audio.play")}
            data-testid="player-toggle"
            data-state={ps.status}
            onClick={() => player.toggle()}
          >
            <Icon name={playing ? "pause" : "play"} />
          </button>
          <button
            type="button"
            className="btn btn-icon"
            aria-label={t(locale, "audio.next")}
            data-testid="player-next"
            onClick={() => player.step(1)}
          >
            <Icon name={locale === "ar" ? "prev" : "next"} />
          </button>
        </div>
      </div>
      {min ? null : (
        <div className="player-row player-opts">
          <label className="inline-field">
            <span>{t(locale, "audio.reciter")}</span>
            <select
              value={prefs.reciter}
              data-testid="player-reciter"
              onChange={(e) => {
                const reciter = e.target.value;
                audioStore.set((p) => ({ ...p, reciter }));
                player.reciterChanged();
              }}
            >
              {RECITERS.map((r) => (
                <option key={r.folder} value={r.folder}>
                  {locale === "ar" ? r.ar : r.en}
                </option>
              ))}
            </select>
          </label>
          <label className="inline-field">
            <span>{t(locale, "audio.repeat")}</span>
            <select
              value={prefs.repeat}
              data-testid="player-repeat"
              onChange={(e) => audioStore.set((p) => ({ ...p, repeat: Number(e.target.value) }))}
            >
              {REPEAT_CHOICES.map((n) => (
                <option key={n} value={n}>
                  {t(locale, "audio.times", { n: localizeDigits(n, locale) })}
                </option>
              ))}
            </select>
          </label>
          <label className="inline-field">
            <span>{t(locale, "audio.speed")}</span>
            <select
              value={prefs.speed}
              data-testid="player-speed"
              onChange={(e) => audioStore.set((p) => ({ ...p, speed: Number(e.target.value) }))}
            >
              {SPEED_CHOICES.map((n) => (
                <option key={n} value={n}>
                  {localizeDigits(`${n}×`, locale)}
                </option>
              ))}
            </select>
          </label>
          <label className="inline-field player-check">
            <input
              type="checkbox"
              checked={prefs.tafsir}
              data-testid="player-tafsir"
              onChange={(e) => {
                const tafsir = e.target.checked;
                audioStore.set((p) => ({ ...p, tafsir }));
              }}
            />
            <span>{t(locale, "audio.withTafsir")}</span>
          </label>
        </div>
      )}
      {ps.status === "error" && ps.error ? (
        <p className="alert alert-error player-error" role="alert" data-testid="player-error">
          {t(locale, ERROR_KEYS[ps.error])}
        </p>
      ) : null}
    </section>
  );
}
