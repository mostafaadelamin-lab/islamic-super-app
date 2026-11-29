"use client";
import Link from "next/link";
import { useEffect, useState } from "react";
import type { Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { localizeDigits } from "@/lib/digits";
import { resolveLocation } from "@/lib/cities";
import { prayerStore } from "@/lib/settings";
import { useStore } from "@/hooks/useStore";
import { TRAVEL, distanceKm, travelStore, tripStep, type TravelHome } from "@/lib/travel";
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

function position(): Promise<GeolocationPosition> {
  return new Promise((ok, fail) => {
    if (!("geolocation" in navigator)) {
      fail(new Error("no geolocation"));
      return;
    }
    navigator.geolocation.getCurrentPosition(ok, fail, {
      enableHighAccuracy: false,
      maximumAge: 10 * 60_000,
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
    </section>
  );
}

/** «يبدو أنك مسافر»: while a page is open, once per trip (only when on and location is already allowed). */
export function TravelBanner({ locale }: { locale: Locale }) {
  const [shown, setShown] = useState<number | null>(null);
  useEffect(() => {
    const prefs = travelStore.get();
    if (!prefs.on || !prefs.home) return;
    const home = prefs.home;
    let gone = false;
    void (async () => {
      if (!(await allowed())) return;
      try {
        const p = await position();
        if (gone) return;
        const d = distanceKm(home.lat, home.lng, p.coords.latitude, p.coords.longitude);
        const step = tripStep(d, travelStore.get().notified);
        if (step === "notify") {
          travelStore.set((v) => ({ ...v, notified: true }));
          setShown(d);
        } else if (step === "reset") {
          travelStore.set((v) => ({ ...v, notified: false }));
        }
      } catch {
        /* no position: nothing to show */
      }
    })();
    return () => {
      gone = true;
    };
  }, []);
  if (shown === null) return null;
  const home = travelStore.get().home;
  const city = home ? L(locale, home.nameAr, home.nameEn) : "";
  return (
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
  );
}
