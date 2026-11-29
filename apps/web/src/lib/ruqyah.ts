/**
 * «الرقية الشرعية» section (owner 2026-11-29). Data: content/ruqyah/dist/ruqyah.v1.json (tools/ruqyah_build.py):
 * Sheikh Khalid al-Habashi's ruqyah types (his recordings; text for the five the owner transcribed), al-Qahtani's
 * «الرقية الجامعة», Ibn Baz's steps for treating sihr, and the kids' short ruqyah. Ibn Baz's list and the kids'
 * full ruqyah stay in kids.v1.json. Quran passages are references: the text is the KFGQPC text.
 */
import ruqyahJson from "@/generated/ruqyah.json";
import { KIDS, type RuqyahItem } from "@/lib/kids";
import type { Series } from "@/lib/stories";

export interface RuqyahAudio {
  url: string;
  bytes: number;
  seconds: number;
  by: string;
}
export interface RuqyahPageData {
  id: string;
  title: string;
  /** Group of a Habashi type (ayn-sihr, suwar, topics) or "main"; books and kids have none. */
  group?: string;
  src?: string;
  audio?: RuqyahAudio;
  items?: RuqyahItem[];
}
interface RuqyahFile {
  evidence: RuqyahItem[];
  groups: { id: string; title: string }[];
  habashiNote: string;
  types: RuqyahPageData[];
  books: RuqyahPageData[];
  kids: { short: RuqyahPageData };
  madeAudio: Record<string, RuqyahAudio>;
}

export const RUQYAH = ruqyahJson as unknown as RuqyahFile;

/** Every page of the section: /ruqyah/<id>. */
export function ruqyahPages(): RuqyahPageData[] {
  return [
    ...RUQYAH.types,
    {
      id: "ibn-baz",
      title: "رقية ابن باز",
      src: "سماحة الشيخ عبد العزيز بن باز، مجموع الفتاوى ٦/٣٦٨",
      items: KIDS.ruqyah.items,
      ...(RUQYAH.madeAudio.ibnbaz ? { audio: RUQYAH.madeAudio.ibnbaz } : {}),
    },
    ...RUQYAH.books,
    RUQYAH.kids.short,
    {
      id: "kids-full",
      title: "رقية الأطفال الكاملة",
      items: KIDS.ruqyahKids.items,
      ...(RUQYAH.madeAudio["kids-full"] ? { audio: RUQYAH.madeAudio["kids-full"] } : {}),
    },
  ];
}

export const ruqyahPage = (id: string): RuqyahPageData | undefined => ruqyahPages().find((p) => p.id === id);

/** The recordings of one group of types as a series for the episode player (listen, resume, download). */
export function ruqyahSeries(id: string, title: string, pages: RuqyahPageData[], narrator: string): Series {
  return {
    id: `ruqyah-${id}`,
    title: { ar: title, en: title },
    narrator: { ar: narrator, en: narrator },
    source: "",
    sourceUrl: null,
    licence: "",
    episodes: pages
      .filter((p) => p.audio)
      .map((p) => ({
        id: p.id,
        title: { ar: p.title, en: p.title },
        url: p.audio!.url,
        durationSec: p.audio!.seconds,
        story: null,
        status: "approved" as const,
        reviewer: null,
      })),
  };
}
