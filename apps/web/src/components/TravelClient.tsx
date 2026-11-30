"use client";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import type { Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { resolveLocation } from "@/lib/cities";
import { prayerStore } from "@/lib/settings";
import { useStore } from "@/hooks/useStore";
import {
  PLACES_URL,
  QUIET_AFTER_NO_MS,
  TRAVEL,
  askDue,
  distanceKm,
  duaById,
  parsePlaces,
  placeAt,
  travelStore,
  tripStep,
  type TravelHome,
  type TravelPlace,
} from "@/lib/travel";
import { Icon } from "./Icon";
import { TRAVEL_CSS, ts } from "./travel-page";

const L = (locale: Locale, ar: string, en: string): string => (locale === "ar" ? ar : en);
const km = (n: number, locale: Locale): string => localizeDigits(Math.round(n), locale);

/** «دعاء الركوب والسفر»: the three duas of «حصن المسلم» with their recordings. */
export function TravelDuaCard({ locale, initial = "ride" }: { locale: Locale; initial?: string }) {
  const [id, setId] = useState(initial);
  const d = TRAVEL.duas.find((x) => x.id === id) ?? TRAVEL.duas[0];
  if (!d) return null;
  return (
    <section className="card" data-testid="travel-dua-card">
      <style>{TRAVEL_CSS}</style>
      <h2 className="section-title">
        <Icon name="car" /> {ts(locale, "duaCard")}
      </h2>
      <div className="tv-tabs">
        {TRAVEL.duas.map((x) => (
          <button
            key={x.id}
            type="button"
            className="chip"
            aria-pressed={x.id === d.id ? "true" : "false"}
            data-testid={`travel-dua-tab-${x.id}`}
            onClick={() => setId(x.id)}
          >
            {L(locale, x.titleAr, x.titleEn)}
          </button>
        ))}
      </div>
      <p className="tv-dua" lang="ar" dir="rtl" data-testid="travel-dua-text">
        {d.text}
      </p>
      <span className="muted small tv-src">
        {ts(locale, "hisn")} · {L(locale, d.sourceAr, d.sourceEn)}
      </span>
      <div className="tv-audio">
        <audio key={d.id} controls preload="none" src={d.url} aria-label={ts(locale, "listen")} />
      </div>
    </section>
  );
}

/** Home by default: the prayer-times city. */
function defaultHome(): TravelHome {
  const loc = resolveLocation(prayerStore.get());
  return {
    lat: loc.lat,
    lng: loc.lng,
    nameAr: loc.city?.nameAr ?? "مكاني",
    nameEn: loc.city?.nameEn ?? "My place",
  };
}

function position(precise = false): Promise<GeolocationPosition> {
  return new Promise((ok, fail) => {
    if (!("geolocation" in navigator)) {
      fail(new Error("no geolocation"));
      return;
    }
    navigator.geolocation.getCurrentPosition(ok, fail, {
      enableHighAccuracy: precise,
      maximumAge: precise ? 60_000 : 10 * 60_000,
      timeout: 20_000,
    });
  });
}

/** Has the browser already allowed location? (never asks) */
async function allowed(): Promise<boolean> {
  try {
    const p = await navigator.permissions.query({ name: "geolocation" as PermissionName });
    return p.state === "granted";
  } catch {
    return false;
  }
}

/** The switch, home city and the distance now. */
export function TravelAlertCard({ locale }: { locale: Locale }) {
  const prefs = useStore(travelStore);
  const [now, setNow] = useState<number | null>(null);
  const [denied, setDenied] = useState(false);
  const home = prefs.home ?? defaultHome();
  const city = L(locale, home.nameAr, home.nameEn);

  async function measure(h: TravelHome): Promise<void> {
    const p = await position();
    setNow(distanceKm(h.lat, h.lng, p.coords.latitude, p.coords.longitude));
  }

  async function turnOn(): Promise<void> {
    setDenied(false);
    const h = prefs.home ?? defaultHome();
    try {
      await measure(h);
      travelStore.set((v) => ({ ...v, on: true, home: h }));
    } catch {
      setDenied(true);
    }
  }

  async function askOn(): Promise<void> {
    setDenied(false);
    try {
      await position(true);
      travelStore.set((v) => ({ ...v, ask: true }));
    } catch {
      setDenied(true);
    }
  }

  async function homeHere(): Promise<void> {
    setDenied(false);
    try {
      const p = await position();
      const h = {
        lat: p.coords.latitude,
        lng: p.coords.longitude,
        nameAr: ts("ar", "myPlace"),
        nameEn: ts("en", "myPlace"),
      };
      travelStore.set((v) => ({ ...v, home: h, notified: false }));
      setNow(0);
    } catch {
      setDenied(true);
    }
  }

  return (
    <section className="card" data-testid="travel-alert-card">
      <style>{TRAVEL_CSS}</style>
      <h2 className="section-title">
        <Icon name="plane" /> {ts(locale, "alertTitle")}
      </h2>
      <p>{ts(locale, "alertBody", { km: km(TRAVEL.distanceKm, locale) })}</p>
      <div className="tv-row">
        {prefs.on ? (
          <button
            type="button"
            className="btn btn-sm"
            data-testid="travel-alert-off"
            onClick={() => travelStore.set((v) => ({ ...v, on: false, notified: false }))}
          >
            {ts(locale, "alertOff")}
          </button>
        ) : (
          <button
            type="button"
            className="btn btn-primary btn-sm"
            data-testid="travel-alert-on"
            onClick={turnOn}
          >
            {ts(locale, "alertOn")}
          </button>
        )}
        <span className="muted small">{ts(locale, "alertHint")}</span>
      </div>
      {denied ? (
        <p className="alert" role="status">
          {ts(locale, "denied")}
        </p>
      ) : null}
      <p className="tv-row">
        <Icon name="location" /> <strong>{ts(locale, "home")}:</strong>{" "}
        <span data-testid="travel-home">{city}</span>
        <button type="button" className="btn btn-sm" onClick={homeHere} data-testid="travel-home-here">
          <Icon name="myLocation" /> {ts(locale, "homeHere")}
        </button>
      </p>
      {now !== null ? (
        <p className="muted" data-testid="travel-now">
          {ts(locale, "now", { km: km(now, locale), city })}
        </p>
      ) : null}
      <p className="muted small">{ts(locale, "alertLimit")}</p>
      <h3 className="section-title" style={{ marginTop: "var(--space-md)" }}>
        <Icon name="plane" /> {ts(locale, "askTitle")}
      </h3>
      <p>{ts(locale, "askBody")}</p>
      <div className="tv-row">
        {prefs.ask ? (
          <button
            type="button"
            className="btn btn-sm"
            data-testid="travel-ask-off"
            onClick={() => travelStore.set((v) => ({ ...v, ask: false }))}
          >
            {ts(locale, "askOff")}
          </button>
        ) : (
          <button type="button" className="btn btn-primary btn-sm" data-testid="travel-ask-on" onClick={askOn}>
            {ts(locale, "askOn")}
          </button>
        )}
        <span className="muted small">{ts(locale, "askHint")}</span>
      </div>
    </section>
  );
}

let placesCache: Promise<TravelPlace[]> | null = null;

/** The places list, fetched once (about 200 KB) and only when «هل أنت مسافر؟» is on. */
function loadPlaces(): Promise<TravelPlace[]> {
  placesCache ??= fetch(PLACES_URL)
    .then((r) => (r.ok ? r.json() : null))
    .then(parsePlaces)
    .catch(() => {
      placesCache = null;
      return [];
    });
  return placesCache;
}

/**
 * While a page is open (only when on and location is already allowed): «يبدو أنك مسافر» once per trip, and
 * «هل أنت مسافر؟» at an airport, travel station or port, where «نعم» plays the travel dua and shows its text.
 */
export function TravelBanner({ locale }: { locale: Locale }) {
  const [shown, setShown] = useState<number | null>(null);
  const [asked, setAsked] = useState<TravelPlace | null>(null);
  const [playing, setPlaying] = useState(false);
  const audio = useRef<HTMLAudioElement | null>(null);
  useEffect(() => {
    const prefs = travelStore.get();
    if (!(prefs.on && prefs.home) && !prefs.ask) return;
    let gone = false;
    void (async () => {
      if (!(await allowed())) return;
      try {
        const p = await position(prefs.ask);
        if (gone) return;
        const home = prefs.home;
        if (prefs.on && home) {
          const d = distanceKm(home.lat, home.lng, p.coords.latitude, p.coords.longitude);
          const step = tripStep(d, travelStore.get().notified);
          if (step === "notify") {
            travelStore.set((v) => ({ ...v, notified: true }));
            setShown(d);
          } else if (step === "reset") {
            travelStore.set((v) => ({ ...v, notified: false }));
          }
        }
        if (prefs.ask) {
          const place = placeAt(await loadPlaces(), p.coords.latitude, p.coords.longitude, p.coords.accuracy);
          if (gone || !place || !askDue(travelStore.get(), place.id, Date.now())) return;
          travelStore.set((v) => ({ ...v, askedId: place.id, askedAt: Date.now() }));
          setAsked(place);
        }
      } catch {
        /* no position: nothing to show */
      }
    })();
    return () => {
      gone = true;
      audio.current?.pause();
    };
  }, []);

  const dua = duaById("travel");
  function yes(): void {
    if (dua) {
      const a = new Audio(dua.url);
      audio.current = a;
      a.onended = () => setPlaying(false);
      void a.play().catch(() => setPlaying(false));
    }
    setPlaying(true);
  }
  function no(): void {
    travelStore.set((v) => ({ ...v, quietUntil: Date.now() + QUIET_AFTER_NO_MS }));
    setAsked(null);
  }
  function close(): void {
    audio.current?.pause();
    setPlaying(false);
    setAsked(null);
  }

  const home = travelStore.get().home;
  const city = home ? L(locale, home.nameAr, home.nameEn) : "";
  return (
    <>
      {asked ? (
        <div className="tv-banner" role="status" data-testid="travel-ask">
          <style>{TRAVEL_CSS}</style>
          <Icon name="plane" size={28} />
          {playing && dua ? (
            <div>
              <strong>{ts(locale, "travelDua")}</strong>
              <p className="tv-ask-dua" lang="ar" dir="rtl" data-testid="travel-ask-dua">
                {dua.text}
              </p>
            </div>
          ) : (
            <div>
              <strong>{ts(locale, "askQ")}</strong>
              <p>
                {ts(locale, "askHere", {
                  place: ts(locale, asked.kind === "a" ? "placeA" : asked.kind === "p" ? "placeP" : "placeB"),
                })}
              </p>
            </div>
          )}
          {playing ? (
            <button type="button" className="btn btn-sm" data-testid="travel-ask-stop" onClick={close}>
              {ts(locale, "stop")}
            </button>
          ) : (
            <span className="tv-ask-btns">
              <button type="button" className="btn btn-sm" data-testid="travel-ask-yes" onClick={yes}>
                {ts(locale, "yes")}
              </button>
              <button type="button" className="btn btn-sm" data-testid="travel-ask-no" onClick={no}>
                {ts(locale, "no")}
              </button>
            </span>
          )}
        </div>
      ) : null}
      {shown !== null ? (
        <div className="tv-banner" role="status" data-testid="travel-banner">
          <style>{TRAVEL_CSS}</style>
          <Icon name="plane" size={28} />
          <div>
            <strong>{ts(locale, "bannerTitle")}</strong>
            <p>{ts(locale, "bannerBody", { km: km(shown, locale), city })}</p>
          </div>
          <Link className="btn btn-sm" href={href(locale, "rukhas/traveler")} onClick={() => setShown(null)}>
            {ts(locale, "bannerOpen")}
          </Link>
          <button type="button" className="tv-x" aria-label={ts(locale, "close")} onClick={() => setShown(null)}>
            <Icon name="close" />
          </button>
        </div>
      ) : null}
    </>
  );
}
