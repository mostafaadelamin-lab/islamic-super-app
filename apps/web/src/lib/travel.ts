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
  /** «هل أنت مسافر؟» at airports, travel stations and ports (owner 2026-11-30), off until turned on. */
  ask: boolean;
  /** The last place asked about and when (ms), and no asking until [quietUntil] after «لا». */
  askedId: string;
  askedAt: number;
  quietUntil: number;
}

const DEFAULT: TravelPrefs = { on: false, home: null, notified: false, ask: false, askedId: "", askedAt: 0, quietUntil: 0 };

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
  const num = (v: unknown): number => (typeof v === "number" && Number.isFinite(v) ? v : 0);
  return {
    on: o.on === true,
    home,
    notified: o.notified === true,
    ask: o.ask === true,
    askedId: typeof o.askedId === "string" ? o.askedId : "",
    askedAt: num(o.askedAt),
    quietUntil: num(o.quietUntil),
  };
}

/** Per browser (a convenience): on/off, home, and whether this trip was already shown. Nothing is sent. */
export const travelStore = createStore<TravelPrefs>("rattil.travel", DEFAULT, sanitize);

// «هل أنت مسافر؟» (owner 2026-11-30): airports (OurAirports, public domain) and intercity bus/microbus stations and
// ports (OpenStreetMap, ODbL), the same lists as the app (tools/stations_build.py writes this file too).
export const PLACES_URL = "/data/travel-places.v1.json";

/** "a" airport, "b" bus/microbus station, "p" port. */
export type PlaceKind = "a" | "b" | "p";

export interface TravelPlace {
  id: string;
  lat: number;
  lng: number;
  km: number;
  kind: PlaceKind;
}

export function parsePlaces(raw: unknown): TravelPlace[] {
  const list = (raw as { places?: unknown[] } | null)?.places;
  if (!Array.isArray(list)) return [];
  const out: TravelPlace[] = [];
  for (const r of list) {
    if (!Array.isArray(r) || r.length < 5) continue;
    const [id, lat, lng, km, kind] = r as [unknown, unknown, unknown, unknown, unknown];
    if (typeof id !== "string" || typeof lat !== "number" || typeof lng !== "number" || typeof km !== "number") continue;
    if (kind !== "a" && kind !== "b" && kind !== "p") continue;
    out.push({ id, lat, lng, km, kind });
  }
  return out;
}

/** A station or port is a few hundred metres across: it needs a position within this many metres. */
export const STATION_ACCURACY_M = 300;
export const AIRPORT_ACCURACY_M = 3000;
/** Once per place a day, and not again for a few hours after «لا» (same as the app). */
export const PLACE_GAP_MS = 24 * 60 * 60_000;
export const QUIET_AFTER_NO_MS = 6 * 60 * 60_000;

/** The travel place at a position, or null (same rule as the app's placeAt). */
export function placeAt(places: TravelPlace[], lat: number, lng: number, accuracyM: number): TravelPlace | null {
  if (accuracyM > AIRPORT_ACCURACY_M) return null;
  for (const a of places) {
    if (Math.abs(a.lat - lat) > 0.2 || Math.abs(a.lng - lng) > 0.3) continue;
    if (a.kind !== "a" && accuracyM > STATION_ACCURACY_M) continue;
    if (distanceKm(a.lat, a.lng, lat, lng) <= a.km) return a;
  }
  return null;
}

/** May «هل أنت مسافر؟» be asked about [id] now? */
export function askDue(p: TravelPrefs, id: string, now: number): boolean {
  if (!p.ask || now < p.quietUntil) return false;
  return !(p.askedId === id && now - p.askedAt < PLACE_GAP_MS);
}
