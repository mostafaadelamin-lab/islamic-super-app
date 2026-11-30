/**
 * «شكل المصحف المطبوع» (owner 2026-11-20): a Mushaf page drawn with the King Fahd Complex's own font for that
 * page (QCF v2), line by line like the printed Madinah Mushaf. /data/printed/{page}.json (built from
 * content/quran/dist/mushaf-printed.v1.json by scripts/prepare-content.mjs) holds only the fonts' drawing codes
 * with the ayah of every word; the Quran text is not stored there and never changed.
 */
import { useEffect, useState } from "react";
import { withBase } from "./base-path";

/** ["S", surah] title band, ["B", surah] basmala, or the words [surah, ayah, glyph, end] of a text line. */
export type PrintedLine = ["S", number] | ["B", number] | [number, number, string, number][];
export interface PrintedPage {
  page: number;
  family: string;
  lines: PrintedLine[];
  /** Canonical text of 1:1, drawn on basmala lines in the standard Quran font. */
  basmala: string;
}

/**
 * Which page fonts draw the printed look: "madina" = QCF v2 (black, like the printed Madinah Mushaf), "tajweed" =
 * «المصحف المجوّد» (owner 2026-11-30): the QCF v4 page fonts, the same King Fahd Complex glyph codes, pages and lines
 * as v2 with every letter coloured by its tajweed rule (colour layers inside the font, coloured by Quran.com). The
 * fonts are used exactly as published: nothing in them is changed.
 */
export type PrintedKind = "madina" | "tajweed";
/**
 * Owner 2026-11-30 («QCF4 مع مراجعة شيخ»): the tajweed fonts are a new drawing of the Complex's glyphs (2025) that can't
 * be proven letter-for-letter by fingerprint like the Uthmani text, so «المصحف المجوّد» stays hidden until a sheikh has
 * reviewed the comparison sheet (project files _sync/tajweed-mushaf/review). Set true only after that approval.
 */
export const TAJWEED_MUSHAF_ENABLED: boolean = process.env.NEXT_PUBLIC_TAJWEED_MUSHAF === "1";
const FONT_URLS: Record<PrintedKind, string> = {
  madina: "https://static.qurancdn.com/fonts/quran/hafs/v2/woff2/p{page}.woff2",
  tajweed: "https://verses.quran.foundation/fonts/quran/hafs/v4/colrv1/woff2/p{page}.woff2",
};
export const printedFamily = (page: number, kind: PrintedKind = "madina"): string =>
  `${kind === "tajweed" ? "QCF4P" : "QCF2P"}${page}`;

const key = (page: number, kind: PrintedKind): string => `${kind}:${page}`;
const ready = new Map<string, PrintedPage>();
const pending = new Map<string, Promise<PrintedPage | null>>();

/** The page when its layout and font are already loaded, else null. */
export function printedIfReady(page: number, kind: PrintedKind = "madina"): PrintedPage | null {
  return ready.get(key(page, kind)) ?? null;
}

/**
 * Owner 2026-11-26: the Madina font can be saved once for the whole Mushaf and read without internet. Saved
 * pages (layout + font) live in Cache Storage; a page found there is never downloaded again. The cache name
 * does not start with "rattil-", so the service worker's clean-up on a new website version leaves it alone.
 * Bump the name only if the printed layout files ever change.
 */
export const PRINTED_CACHE = "mushaf-printed-v2";
/** The tajweed fonts are saved apart, so either font can be saved or not on its own. */
export const TAJWEED_CACHE = "mushaf-tajweed-v4";
const cacheName = (kind: PrintedKind): string => (kind === "tajweed" ? TAJWEED_CACHE : PRINTED_CACHE);
export const PRINTED_PAGES = 604;
const layoutUrl = (page: number): string => withBase(`/data/printed/${page}.json`);
export const printedFontUrl = (page: number, kind: PrintedKind = "madina"): string =>
  FONT_URLS[kind].replace("{page}", String(page));
const fontUrl = printedFontUrl;
export const printedOfflineSupported = (): boolean => typeof caches !== "undefined";

async function fromCache(url: string, kind: PrintedKind = "madina"): Promise<Response | null> {
  if (!printedOfflineSupported()) return null;
  try {
    return (await (await caches.open(cacheName(kind))).match(url)) ?? null;
  } catch {
    return null;
  }
}

/** How many pages (layout and font both) are saved in the browser. */
export async function printedSavedCount(kind: PrintedKind = "madina"): Promise<number> {
  if (!printedOfflineSupported()) return 0;
  try {
    const keys = new Set((await (await caches.open(cacheName(kind))).keys()).map((r) => r.url));
    const abs = (u: string): string => new URL(u, location.href).href;
    let n = 0;
    for (let p = 1; p <= PRINTED_PAGES; p++)
      if (keys.has(abs(layoutUrl(p))) && keys.has(abs(fontUrl(p, kind)))) n++;
    return n;
  } catch {
    return 0;
  }
}

/**
 * Saves the Madina font (and page layout) of [pages], four at a time. Pages already saved are skipped, so
 * calling it again after a cut connection carries on where it stopped. Resolves true when all are saved.
 */
export async function downloadPrinted(
  pages: readonly number[],
  onProgress: (done: number) => void,
  signal?: AbortSignal,
  fetchImpl: typeof fetch = fetch,
  kind: PrintedKind = "madina",
): Promise<boolean> {
  if (!printedOfflineSupported()) return false;
  const cache = await caches.open(cacheName(kind));
  let next = 0;
  let done = 0;
  let failed = false;
  const save = async (url: string): Promise<void> => {
    if (await cache.match(url)) return;
    const r = await fetchImpl(url, { mode: "cors", signal });
    if (!r.ok) throw new Error(`${url} ${r.status}`);
    await cache.put(url, r);
  };
  const worker = async (): Promise<void> => {
    while (!failed && next < pages.length) {
      const p = pages[next++] as number;
      try {
        await save(layoutUrl(p));
        await save(fontUrl(p, kind));
      } catch {
        failed = true;
        return;
      }
      onProgress(++done);
    }
  };
  await Promise.all([worker(), worker(), worker(), worker()]);
  return !failed;
}

export const ALL_PAGES: readonly number[] = Array.from({ length: PRINTED_PAGES }, (_, i) => i + 1);

/** Saves the whole Mushaf's Madina font once. */
export const downloadAllPrinted = (
  onProgress: (done: number) => void,
  signal?: AbortSignal,
  fetchImpl: typeof fetch = fetch,
  kind: PrintedKind = "madina",
): Promise<boolean> => downloadPrinted(ALL_PAGES, onProgress, signal, fetchImpl, kind);

/** Whether every page in [pages] is saved. */
export async function printedSavedIn(
  pages: readonly number[],
  kind: PrintedKind = "madina",
): Promise<boolean> {
  if (!printedOfflineSupported()) return false;
  try {
    const cache = await caches.open(cacheName(kind));
    for (const p of pages)
      if (!(await cache.match(layoutUrl(p))) || !(await cache.match(fontUrl(p, kind)))) return false;
    return true;
  } catch {
    return false;
  }
}

/** The running download (one at a time), shown by the reader's progress bar. */
export interface PrintedJob {
  running: boolean;
  done: number;
  total: number;
  failed: boolean;
  /** Set when a job has finished in this visit (the bar then shows «محفوظ» / «تعذّر»). */
  finished: boolean;
  /** Which font the job saves. */
  kind: PrintedKind;
}
let job: PrintedJob = { running: false, done: 0, total: 0, failed: false, finished: false, kind: "madina" };
const jobListeners = new Set<() => void>();
const setJob = (j: PrintedJob): void => {
  job = j;
  jobListeners.forEach((f) => f());
};
export const printedJob = (): PrintedJob => job;
export function subscribePrintedJob(f: () => void): () => void {
  jobListeners.add(f);
  return () => jobListeners.delete(f);
}
export function dismissPrintedJob(): void {
  if (!job.running) setJob({ ...job, finished: false });
}
export async function startPrintedDownload(
  pages: readonly number[],
  kind: PrintedKind = "madina",
): Promise<void> {
  if (job.running) return;
  setJob({ running: true, done: 0, total: pages.length, failed: false, finished: false, kind });
  const ok = await downloadPrinted(pages, (done) => setJob({ ...job, done }), undefined, fetch, kind);
  setJob({ ...job, running: false, failed: !ok, finished: true });
}

export function loadPrintedPage(
  page: number,
  fetchImpl: typeof fetch = fetch,
  kind: PrintedKind = "madina",
): Promise<PrintedPage | null> {
  const k = key(page, kind);
  const hit = ready.get(k);
  if (hit) return Promise.resolve(hit);
  let p = pending.get(k);
  if (!p) {
    p = (async () => {
      try {
        const r =
          (await fromCache(layoutUrl(page), kind)) ??
          (await fromCache(layoutUrl(page))) ??
          (await fetchImpl(layoutUrl(page)));
        if (!r.ok) return null;
        const { lines, basmala } = (await r.json()) as { lines: PrintedLine[]; basmala: string };
        const family = printedFamily(page, kind);
        if (typeof FontFace !== "undefined" && typeof document !== "undefined") {
          const saved = await fromCache(fontUrl(page, kind), kind);
          const face = new FontFace(
            family,
            saved ? await saved.arrayBuffer() : `url(${fontUrl(page, kind)})`,
            {
              display: "block",
            },
          );
          await face.load();
          document.fonts.add(face);
        }
        const out = { page, family, lines, basmala };
        ready.set(k, out);
        return out;
      } catch {
        return null;
      } finally {
        pending.delete(k);
      }
    })();
    pending.set(k, p);
  }
  return p;
}

/** The printed page when [enabled], loading it (and the next and previous pages) on demand. */
export function usePrintedPage(
  page: number,
  enabled: boolean,
  kind: PrintedKind = "madina",
): PrintedPage | null {
  const [, bump] = useState(0);
  useEffect(() => {
    if (!enabled) return;
    let alive = true;
    void loadPrintedPage(page, fetch, kind).then((p) => {
      if (alive && p) bump((n) => n + 1);
      // warm the neighbours for page turns
      if (page < 604) void loadPrintedPage(page + 1, fetch, kind);
      if (page > 1) void loadPrintedPage(page - 1, fetch, kind);
    });
    return () => {
      alive = false;
    };
  }, [page, enabled, kind]);
  return enabled ? printedIfReady(page, kind) : null;
}
