/**
 * «دعاء الركوب» and the traveller's notice on the website (owner 2026-11-29). The texts come from
 * content/travel/travel.v1.json (tools/travel_build.py): the duas from «حصن المسلم», the hadith from
 * Sahih Muslim, and the explanation as Ibn Baz's fatwas from «الرخص الشرعية». The same file feeds the app.
 *
 * A browser cannot know that the car connected, and cannot check the position while the site is closed, so
 * the site shows the duas as cards and checks the distance from home only while a page is open.
 */
import bundle from "@/generated/travel.json";
import { createStore } from "./store";

export interface TravelDua {
  id: string;
  titleAr: string;
  titleEn: string;
  text: string;
  hisnChapter: string;
  url: string;
  asset: string;
  sourceAr: string;
  sourceEn: string;
}

export interface TravelContent {
  version: number;
  distanceKm: number;
  distanceFatwa: number;
  duas: TravelDua[];
  hadith: { text: string; sourceAr: string; sourceEn: string; url: string };
  explain: number[];
  topics: string[];
}

export const TRAVEL = bundle as unknown as TravelContent;

/** Back within this distance of home (km): the next trip may notify again (same as the app). */
export const RESET_KM = 25;

export const duaById = (id: string): TravelDua | undefined => TRAVEL.duas.find((d) => d.id === id);

/** Great-circle distance in km. */
export function distanceKm(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const r = (d: number): number => (d * Math.PI) / 180;
  const dLat = r(lat2 - lat1);
  const dLng = r(lng2 - lng1);
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(r(lat1)) * Math.cos(r(lat2)) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export type TripStep = "none" | "notify" | "reset";

/** The first time ≥ limit km from home on a trip: notify; back within RESET_KM: the trip is over. */
export function tripStep(km: number, notified: boolean, limitKm: number = TRAVEL.distanceKm): TripStep {
  if (!notified && km >= limitKm) return "notify";
  if (notified && km <= RESET_KM) return "reset";
  return "none";
}

export interface TravelHome {
  lat: number;
  lng: number;
  nameAr: string;
  nameEn: string;
}

export interface TravelPrefs {
  on: boolean;
  home: TravelHome | null;
  notified: boolean;
}

const DEFAULT: TravelPrefs = { on: false, home: null, notified: false };

function sanitize(raw: unknown): TravelPrefs {
  if (!raw || typeof raw !== "object") return DEFAULT;
  const o = raw as Record<string, unknown>;
  const h = o.home as Record<string, unknown> | null | undefined;
  const home =
    h &&
    typeof h.lat === "number" &&
    typeof h.lng === "number" &&
    Number.isFinite(h.lat) &&
    Number.isFinite(h.lng)
      ? {
          lat: h.lat,
          lng: h.lng,
          nameAr: typeof h.nameAr === "string" ? h.nameAr : "",
          nameEn: typeof h.nameEn === "string" ? h.nameEn : "",
        }
      : null;
  return { on: o.on === true, home, notified: o.notified === true };
}

/** Per browser (a convenience): on/off, home, and whether this trip was already shown. Nothing is sent. */
export const travelStore = createStore<TravelPrefs>("rattil.travel", DEFAULT, sanitize);
