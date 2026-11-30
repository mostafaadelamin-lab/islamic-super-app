"use client";

import { useEffect, useState, useSyncExternalStore } from "react";
import { t, type Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { pageForAyah, surahMeta } from "@/lib/pages";
import { prefsStore } from "@/lib/settings";
import {
  ALL_PAGES,
  dismissPrintedJob,
  printedJob,
  printedOfflineSupported,
  printedSavedIn,
  startPrintedDownload,
  type PrintedKind,
  TAJWEED_MUSHAF_ENABLED,
  subscribePrintedJob,
} from "@/lib/mushaf-printed";

const useJob = () => useSyncExternalStore(subscribePrintedJob, printedJob, printedJob);

/** The pages of surah [s] in the Madinah Mushaf. */
export function surahPages(s: number): number[] {
  const n = surahMeta(s)?.ayahCount ?? 1;
  const a = pageForAyah(s, 1);
  const b = pageForAyah(s, n);
  return Array.from({ length: b - a + 1 }, (_, i) => a + i);
}

/**
 * Owner 2026-11-27: «تغيير الخط» opens three choices: switch the font, download this surah's Madina font, or
 * download the whole Mushaf's Madina font once. Pages already saved are never downloaded again; no file size shown.
 */
export function MushafFontMenu({
  locale,
  surah,
  printed,
  tajweed = false,
  onClose,
}: {
  locale: Locale;
  surah: number;
  printed: boolean;
  /** «المصحف المجوّد» is the font in use (the surah / whole-Mushaf downloads then save the tajweed font). */
  tajweed?: boolean;
  onClose: () => void;
}) {
  const j = useJob();
  const kind: PrintedKind = tajweed ? "tajweed" : "madina";
  const [saved, setSaved] = useState<{ surah: boolean; all: boolean; tajweed: boolean } | null>(null);
  const pages = surahPages(surah);
  useEffect(() => {
    let alive = true;
    void Promise.all([
      printedSavedIn(pages, kind),
      printedSavedIn(ALL_PAGES, kind),
      printedSavedIn(ALL_PAGES, "tajweed"),
    ]).then(([s, a, tj]) => alive && setSaved({ surah: s, all: a, tajweed: tj }));
    return () => {
      alive = false;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [surah, kind]);
  const canSave = printedOfflineSupported();
  const download = (list: readonly number[]) => {
    onClose();
    if (!printed) prefsStore.set((p) => ({ ...p, mushafPrinted: true, mushafPrintedV: 3 }));
    void startPrintedDownload(list, kind);
  };
  // Owner 2026-11-30: «المصحف المجوّد», a fourth choice: switch to the tajweed-coloured Mushaf (saved once for reading
  // without internet), or back to the Madina font.
  const toggleTajweed = () => {
    onClose();
    if (tajweed) {
      prefsStore.set((p) => ({ ...p, mushafTajweed: false }));
      return;
    }
    prefsStore.set((p) => ({ ...p, mushafPrinted: true, mushafPrintedV: 3, mushafTajweed: true }));
    if (canSave && saved?.tajweed !== true) void startPrintedDownload(ALL_PAGES, "tajweed");
  };
  const madina = t(locale, "reader.fontMadina");
  const uthmani = t(locale, "reader.fontUthmani");
  const tajweedName = t(locale, "reader.fontTajweed");
  return (
    <div
      className="rd-font-menu"
      role="dialog"
      aria-label={t(locale, "reader.fontMenuTitle")}
      data-testid="font-menu"
    >
      <div className="rd-font-menu-head">
        <strong>{t(locale, "reader.fontMenuTitle")}</strong>
        <button
          type="button"
          className="rd-printed-x"
          aria-label={t(locale, "common.close")}
          onClick={onClose}
        >
          ✕
        </button>
      </div>
      <button
        type="button"
        className="rd-font-opt"
        data-testid="font-opt-switch"
        onClick={() => {
          prefsStore.set((p) => ({ ...p, mushafPrinted: !printed, mushafPrintedV: 3, mushafTajweed: false }));
          onClose();
        }}
      >
        <span>{t(locale, "reader.fontOptSwitch", { font: printed ? uthmani : madina })}</span>
        <small>
          {t(locale, "reader.fontNow", { font: tajweed ? tajweedName : printed ? madina : uthmani })}
        </small>
      </button>
      {canSave ? (
        <>
          <button
            type="button"
            className="rd-font-opt"
            data-testid="font-opt-surah"
            disabled={j.running || saved?.surah === true}
            onClick={() => download(pages)}
          >
            <span>
              {saved?.surah ? "✓ " : "⬇ "}
              {t(locale, "reader.fontOptSurah", { name: surahMeta(surah)?.nameAr ?? String(surah) })}
            </span>
            {saved?.surah ? <small>{t(locale, "reader.fontSaved")}</small> : null}
          </button>
          <button
            type="button"
            className="rd-font-opt"
            data-testid="font-opt-all"
            disabled={j.running || saved?.all === true}
            onClick={() => download(ALL_PAGES)}
          >
            <span>
              {saved?.all ? "✓ " : "⬇ "}
              {t(locale, "reader.fontOptAll")}
            </span>
            <small>
              {saved?.all
                ? t(locale, "reader.fontSaved")
                : t(locale, tajweed ? "reader.fontOptTajweedHint" : "reader.fontOptHint")}
            </small>
          </button>
        </>
      ) : null}
      {TAJWEED_MUSHAF_ENABLED || tajweed ? (
        <>
          <button
            type="button"
            className={`rd-font-opt rd-font-tajweed${tajweed ? " on" : ""}`}
            data-testid="font-opt-tajweed"
            disabled={j.running}
            onClick={toggleTajweed}
          >
            <span>
              {tajweed
                ? t(locale, "reader.fontOptSwitch", { font: madina })
                : `${saved?.tajweed ? "" : canSave ? "⬇ " : ""}${t(locale, "reader.fontOptTajweed")}`}
            </span>
            <small>
              {tajweed ? t(locale, "reader.fontTajweedSub") : t(locale, "reader.fontOptTajweedHint")}
            </small>
          </button>
          {tajweed ? <TajweedLegend locale={locale} /> : null}
        </>
      ) : null}
    </div>
  );
}

/**
 * «معاني الألوان» of «المصحف المجوّد» (owner approved 2026-11-29): the colour of each tajweed rule, as drawn by the
 * fonts' own colour palette.
 */
export const TAJWEED_LEGEND: readonly { color: string; key: string }[] = [
  { color: "#b50000", key: "reader.tjMaddLazim" },
  { color: "#f40000", key: "reader.tjMaddWajib" },
  { color: "#ff7b00", key: "reader.tjMaddJaiz" },
  { color: "#ce9e00", key: "reader.tjMaddTabii" },
  { color: "#09b000", key: "reader.tjGhunna" },
  { color: "#a5a5a5", key: "reader.tjSilent" },
  { color: "#3f48e6", key: "reader.tjTafkhim" },
  { color: "#2fadff", key: "reader.tjQalqala" },
];

export function TajweedLegend({ locale }: { locale: Locale }) {
  return (
    <div className="rd-tj-legend" data-testid="tajweed-legend">
      <strong>{t(locale, "reader.tjLegendTitle")}</strong>
      <ul>
        {TAJWEED_LEGEND.map((x) => (
          <li key={x.key}>
            <span className="rd-tj-dot" style={{ background: x.color }} aria-hidden="true" />
            {t(locale, x.key)}
          </li>
        ))}
        <li>
          <span className="rd-tj-box" aria-hidden="true" />
          {t(locale, "reader.tjBox")}
        </li>
      </ul>
      <small>{t(locale, "reader.tjLegendNote")}</small>
    </div>
  );
}

/** The running Madina-font download: progress, then «محفوظ» or «تعذّر» with ✕. */
export function PrintedDownloadBar({ locale }: { locale: Locale }) {
  const j = useJob();
  if (!j.running && !j.finished) return null;
  if (j.running) {
    return (
      <div className="rd-printed-bar" data-testid="printed-download-bar" role="status">
        <progress max={j.total} value={j.done} aria-hidden="true" />
        <span>
          {t(locale, "reader.printedProgress", {
            done: localizeDigits(j.done, locale),
            total: localizeDigits(j.total, locale),
          })}
        </span>
      </div>
    );
  }
  return (
    <div className="rd-printed-bar" data-testid="printed-download-bar" role="status">
      <span>{j.failed ? t(locale, "reader.printedFailed") : `✓ ${t(locale, "reader.fontSaved")}`}</span>
      <button
        type="button"
        className="rd-printed-x"
        aria-label={t(locale, "common.close")}
        onClick={dismissPrintedJob}
      >
        ✕
      </button>
    </div>
  );
}
