/**
 * «الرُّخَص الشرعية» (owner 2026-11-29): travel, prayer and fasting concessions, as Sheikh Ibn Baz's fatwas
 * copied verbatim from binbaz.org.sa (tools/rukhas_build.py). Only the grouping into sections/topics and the
 * topic titles are ours; the same file feeds the app (apps/mobile/lib/domain/rukhas.dart).
 */
import bundle from "@/generated/rukhas.json";

export type RunKind = "plain" | "aaya" | "hadith" | "hon" | "fn";

/** A piece of fatwa text: plain, a Quran quotation, a hadith, an honorific, or a footnote marker. */
export interface FatwaRun {
  t: string;
  k?: Exclude<RunKind, "plain">;
  /** footnote number (k === "fn") */
  n?: number;
}

export interface Fatwa {
  id: number;
  title: string;
  question: FatwaRun[];
  /** paragraphs */
  answer: FatwaRun[][];
  notes: string[];
  collection: string;
  url: string;
  /** the sheikh's own recording, when the site has one */
  audio: string | null;
}

export interface RukhsaTopic {
  id: string;
  icon: string;
  titleAr: string;
  titleEn: string;
  subAr: string;
  subEn: string;
  fatwas: Fatwa[];
}

export interface RukhsaSection extends Omit<RukhsaTopic, "fatwas"> {
  topics: RukhsaTopic[];
}

export interface Rukhas {
  source: { nameAr: string; nameEn: string; url: string };
  sections: RukhsaSection[];
}

export const RUKHAS = bundle as unknown as Rukhas;
export const GENERAL_ID = "general";

/** The sections shown as categories (the general one is the intro card). */
export const CATEGORIES: readonly RukhsaSection[] = RUKHAS.sections.filter((s) => s.id !== GENERAL_ID);

export const ALL_TOPICS: readonly RukhsaTopic[] = RUKHAS.sections.flatMap((s) => s.topics);

export function topicById(id: string): RukhsaTopic | undefined {
  return ALL_TOPICS.find((t) => t.id === id);
}

export function sectionOf(topicId: string): RukhsaSection | undefined {
  return RUKHAS.sections.find((s) => s.topics.some((t) => t.id === topicId));
}

/** The topic after `id` in reading order (across sections), or undefined at the end. */
export function nextTopic(id: string): RukhsaTopic | undefined {
  const i = ALL_TOPICS.findIndex((t) => t.id === id);
  return i < 0 ? undefined : ALL_TOPICS[i + 1];
}

export const runsText = (runs: readonly FatwaRun[]): string => runs.map((r) => r.t ?? "").join("");

/** Text to share: title, question, answer and the link to the fatwa. */
export function shareText(f: Fatwa): string {
  return [f.title, runsText(f.question), ...f.answer.map(runsText), f.url].join("\n\n");
}

/** The section's or topic's icon in the site's icon set (same mapping as the app's rukhasIcon). */
export const RUKHAS_ICON = {
  plane: "plane",
  mosque: "mosque",
  moon: "moon",
  book: "openBook",
  half: "hourglass",
  join: "joinArrow",
  road: "road",
  sock: "sock",
  cup: "cup",
  car: "car",
  jum: "calendarCheck",
  bed: "bed",
  hand: "hand",
  rain: "rain",
  band: "bandage",
  shield: "shield",
  drop: "drop",
  star: "star",
} as const;

export type RukhasIconKey = keyof typeof RUKHAS_ICON;
export const rukhasIcon = (name: string): (typeof RUKHAS_ICON)[RukhasIconKey] | "book" =>
  name in RUKHAS_ICON ? RUKHAS_ICON[name as RukhasIconKey] : "book";

// --- «آخر ما قرأت»: the last 3 topics opened (per browser, a convenience only) ------------------------------

const RECENT_KEY = "rattil.rukhasRecent";
export const RECENT_MAX = 3;

export function readRecent(): string[] {
  try {
    const v = JSON.parse(localStorage.getItem(RECENT_KEY) ?? "[]") as unknown;
    return Array.isArray(v) ? v.filter((x): x is string => typeof x === "string" && !!topicById(x)) : [];
  } catch {
    return [];
  }
}

export function addRecent(id: string): void {
  try {
    const list = [id, ...readRecent().filter((x) => x !== id)].slice(0, RECENT_MAX);
    localStorage.setItem(RECENT_KEY, JSON.stringify(list));
  } catch {
    /* storage unavailable */
  }
}
