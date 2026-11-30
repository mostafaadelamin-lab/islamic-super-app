/**
 * «الصحابة والقصص» (owner 2026-11-29, under «افهم دينك»): the same stories as the app, built by
 * tools/sahaba_build.py (text copied word for word from published books; book, volume and page under each).
 */
import { withBase } from "./base-path";
import { createStore } from "./store";

export interface SahabaAudio {
  series: string;
  n: number;
  u: string;
  s: number;
  t: string;
  sa: string;
  by: string;
}
export interface QuizItem {
  q: string;
  o: string[];
  a: number;
  proof: string;
}
export interface Quiz {
  review: string;
  items: QuizItem[];
}
export interface SahabaGroup {
  id: string;
  ar: string;
  en: string;
}
export interface SahabaBook {
  ar: string;
  author: string;
  publisher: string;
  en: string;
  url: string;
}
export interface SahabaStory {
  kind: "story";
  id: string;
  group: string;
  ar: string;
  sub?: string;
  book: string;
  vol?: string;
  page?: number;
  minutes: number;
  paras: { t: string }[];
  notes: Record<string, string>;
  audio: SahabaAudio[];
  quiz?: Quiz;
}
export interface SunnahStory {
  kind: "sunnah";
  id: string;
  group: "sunnah";
  ar: string;
  sub?: string;
  hadith: string;
  attribution: string;
  grade: string;
  explanation: string;
  url: string;
  minutes: number;
  audio: SahabaAudio[];
  quiz?: Quiz;
}
export interface ProphetStory {
  kind: "prophet";
  id: string;
  group: "prophets";
  ar: string;
  sub?: string;
  story: string;
  audio: SahabaAudio[];
  quiz?: undefined;
}
export type SahabaItem = SahabaStory | SunnahStory | ProphetStory;

export interface SahabaCatalog {
  groups: SahabaGroup[];
  books: Record<string, SahabaBook>;
  stories: SahabaStory[];
  sunnah: SunnahStory[];
  prophets: ProphetStory[];
  tenHadith?: { text: string; source: string; url: string };
}

export const SAHABA_URL = (): string => withBase("/data/sahaba-1.json");
/**
 * A word-meaning marker right after a word: "{page.n}" — matches "{462.1}", rejects "{462}" and "[462.1]".
 * Tester: https://regex101.com/?regex=%5C%7B(%5Cd%2B%5C.%5Cd%2B)%5C%7D&testString=%D8%A8%D9%8F%D8%B5%D9%92%D8%B1%D9%8E%D9%89%7B462.1%7D
 */
export const MARKER = /\{(\d+\.\d+)\}/g;
export const plain = (t: string): string => t.replace(MARKER, "");

/** Characters of hadith + explanation read in about a minute. */
const CHARS_PER_MINUTE = 900;

type RawSunnah = Omit<SunnahStory, "kind" | "group" | "sub" | "minutes">;
type RawStory = Omit<SahabaStory, "kind">;
type RawProphet = Omit<ProphetStory, "kind" | "group">;
interface RawCatalog {
  groups?: SahabaGroup[];
  books?: Record<string, SahabaBook>;
  stories?: RawStory[];
  sunnah?: RawSunnah[];
  prophets?: RawProphet[];
  tenHadith?: SahabaCatalog["tenHadith"] | null;
}

/** The JSON comes from our own build (tools/sahaba_build.py); null quizzes become undefined. */
export function parseSahaba(raw: unknown): SahabaCatalog {
  const j = (raw ?? {}) as RawCatalog;
  return {
    groups: j.groups ?? [],
    books: j.books ?? {},
    stories: (j.stories ?? []).map((s) => ({
      ...s,
      kind: "story" as const,
      notes: s.notes ?? {},
      audio: s.audio ?? [],
      quiz: s.quiz ?? undefined,
    })),
    sunnah: (j.sunnah ?? []).map((h) => ({
      ...h,
      kind: "sunnah" as const,
      group: "sunnah" as const,
      sub: h.attribution,
      minutes: Math.max(
        1,
        Math.ceil(((h.hadith?.length ?? 0) + (h.explanation?.length ?? 0)) / CHARS_PER_MINUTE),
      ),
      audio: h.audio ?? [],
      quiz: h.quiz ?? undefined,
    })),
    prophets: (j.prophets ?? []).map((p) => ({
      ...p,
      kind: "prophet" as const,
      group: "prophets" as const,
      audio: p.audio ?? [],
      quiz: undefined,
    })),
    tenHadith: j.tenHadith ?? undefined,
  };
}

let cache: Promise<SahabaCatalog> | null = null;

async function fetchSahaba(fetchImpl: typeof fetch): Promise<SahabaCatalog> {
  const r = await fetchImpl(SAHABA_URL());
  if (!r.ok) throw new Error(`sahaba: HTTP ${r.status}`);
  return parseSahaba(await r.json());
}

/** The stories file, fetched once per page (a failed fetch is tried again next time). */
export async function loadSahaba(fetchImpl: typeof fetch = fetch): Promise<SahabaCatalog> {
  cache ??= fetchSahaba(fetchImpl);
  try {
    return await cache;
  } catch (e) {
    cache = null;
    throw e;
  }
}

export function inGroup(c: SahabaCatalog, group: string): SahabaItem[] {
  if (group === "sunnah") return c.sunnah;
  if (group === "prophets") return c.prophets;
  return c.stories.filter((s) => s.group === group);
}
export function byId(c: SahabaCatalog, id: string): SahabaItem | undefined {
  return (
    c.stories.find((s) => s.id === id) ??
    c.sunnah.find((s) => s.id === id) ??
    c.prophets.find((s) => s.id === id)
  );
}

const gcd = (a: number, b: number): number => (b === 0 ? a : gcd(b, a % b));
const DAY_MS = 86_400_000;
/** A step coprime with the pool size walks every story before repeating, mixing the doors. */
const STEP = 37;
/** Day 0 of the rotation (same as the app). */
const EPOCH = Date.UTC(2026, 0, 1);
const coprimeStep = (n: number, step = STEP): number =>
  gcd(step, n) === 1 ? step : coprimeStep(n, step + 1);
/** «قصة اليوم»: the same pick as the app for a calendar day (Companions, women, Successors, Sunnah). */
export function ofDay(c: SahabaCatalog, day: Date): SahabaItem | undefined {
  const pool: SahabaItem[] = [...c.stories.filter((s) => s.group !== "seerah"), ...c.sunnah];
  if (!pool.length) return undefined;
  const d = Math.round((Date.UTC(day.getFullYear(), day.getMonth(), day.getDate()) - EPOCH) / DAY_MS);
  const step = coprimeStep(pool.length);
  return pool[(((d * step) % pool.length) + pool.length) % pool.length];
}

/** The owner reviews every quiz before it is published; until then it shows only with ?review=1. */
export function quizVisible(q: Quiz | undefined): q is Quiz {
  if (!q) return false;
  if (q.review === "approved") return true;
  return typeof window !== "undefined" && new URLSearchParams(window.location.search).get("review") === "1";
}

const strings = (raw: unknown): string[] =>
  Array.isArray(raw) ? raw.filter((x): x is string => typeof x === "string") : [];
const scores = (raw: unknown): Record<string, number> => {
  if (!raw || typeof raw !== "object") return {};
  return Object.fromEntries(
    Object.entries(raw).filter((e): e is [string, number] => typeof e[1] === "number"),
  );
};
/** ✓ قرأتها */
export const sahabaReadStore = createStore<string[]>("rattil.sahabaRead", [], strings);
export const sahabaSavedStore = createStore<string[]>("rattil.sahabaSaved", [], strings);
/** Best quiz score per story (0..3): adults' «اختبر نفسك» and the kids' stars. */
export const sahabaQuizStore = createStore<Record<string, number>>("rattil.sahabaQuiz", {}, scores);

/** «أكمل القراءة»: the page reached in each story (0 = first) and the story read last. */
export const sahabaPageStore = createStore<Record<string, number>>("rattil.sahabaPage", {}, scores);
export const sahabaLastStore = createStore<string>("rattil.sahabaLast", "", (raw) =>
  typeof raw === "string" ? raw : "",
);
export function setStoryPage(id: string, page: number): void {
  sahabaPageStore.set((m) => ({ ...m, [id]: page }));
  sahabaLastStore.set(id);
}

export function setRead(id: string, on: boolean): void {
  sahabaReadStore.set((l) => {
    const rest = l.filter((x) => x !== id);
    return on ? [...rest, id] : rest;
  });
}
export function toggleSaved(id: string): void {
  sahabaSavedStore.set((l) => (l.includes(id) ? l.filter((x) => x !== id) : [id, ...l]));
}
export function setQuizScore(id: string, score: number): void {
  sahabaQuizStore.set((m) => ((m[id] ?? 0) >= score ? m : { ...m, [id]: score }));
}

/** «ركن الأبطال» books: the shelf's picture books about the Companions and the Prophet's life. */
/** Book ids on the kids' shelf (content/kids/learn/learn.json). */
export const HERO_BOOK_IDS: readonly number[] = [
  10123, 10124, 12884, 19605, 10986, 19607, 13041, 13048, 11033,
];
