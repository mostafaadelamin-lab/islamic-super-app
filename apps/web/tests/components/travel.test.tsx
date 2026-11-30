import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import TravelerPage from "@/app/[locale]/rukhas/traveler/page";
import { TravelBanner, TravelDuaCard } from "@/components/TravelClient";
import { ALL_TOPICS, topicById } from "@/lib/rukhas";
import {
  PLACE_GAP_MS,
  RESET_KM,
  TRAVEL,
  askDue,
  distanceKm,
  parsePlaces,
  placeAt,
  travelStore,
  tripStep,
  type TravelPrefs,
} from "@/lib/travel";
import { readRepoJson } from "../repo";

const params = <T extends object>(p: T): Promise<T> => Promise.resolve(p);

describe("«دعاء الركوب» and «رخص المسافر» on the website (owner 2026-11-29)", () => {
  it("is the app's own file: the three Hisn al-Muslim duas, Muslim 686 and Ibn Baz's fatwas", () => {
    const app = readRepoJson<typeof TRAVEL>("apps/mobile/assets/content/travel.v1.json");
    expect(app).toEqual(TRAVEL);
    expect(TRAVEL.duas.map((d) => d.id)).toEqual(["ride", "travel", "return"]);
    for (const d of TRAVEL.duas)
      expect(d.url).toMatch(/^https:\/\/www\.hisnmuslim\.com\/audio\/ar\/\d+\.mp3$/);
    expect(TRAVEL.hadith.url).toBe("https://sunnah.com/muslim:686a");
    expect(TRAVEL.distanceKm).toBe(80);
    const ids = ALL_TOPICS.flatMap((t) => t.fatwas.map((f) => f.id));
    for (const id of TRAVEL.explain) expect(ids).toContain(id);
    for (const t of TRAVEL.topics) expect(topicById(t)).toBeDefined();
  });

  it("once per trip: notify at 80 km, then again only after coming back near home", () => {
    expect(tripStep(79, false)).toBe("none");
    expect(tripStep(80, false)).toBe("notify");
    expect(tripStep(300, true)).toBe("none");
    expect(tripStep(RESET_KM + 1, true)).toBe("none");
    expect(tripStep(RESET_KM, true)).toBe("reset");
    // Cairo → Alexandria is about 180 km.
    expect(Math.round(distanceKm(30.0444, 31.2357, 31.2001, 29.9187))).toBeGreaterThan(170);
  });

  it("the dua card switches between the duas and plays the Hisn al-Muslim recording", () => {
    render(<TravelDuaCard locale="ar" />);
    const ride = TRAVEL.duas[0]!;
    expect(screen.getByTestId("travel-dua-text").textContent).toBe(ride.text);
    expect(document.querySelector("audio")!.getAttribute("src")).toBe(ride.url);
    fireEvent.click(screen.getByTestId("travel-dua-tab-return"));
    expect(screen.getByTestId("travel-dua-text").textContent).toBe(TRAVEL.duas[2]!.text);
  });

  it("the traveller page shows the hadith, the fatwas and the travel topics", async () => {
    travelStore.set({ on: false, home: null, notified: false, ask: false, askedId: "", askedAt: 0, quietUntil: 0 });
    render(await TravelerPage({ params: params({ locale: "ar" }) }));
    expect(screen.getByTestId("traveler-hadith").textContent).toContain(TRAVEL.hadith.text);
    for (const id of TRAVEL.explain) expect(screen.getByTestId(`fatwa-${id}`)).toBeTruthy();
    expect(screen.getByTestId("traveler-topics").querySelectorAll("a").length).toBe(TRAVEL.topics.length);
    expect(screen.getByTestId("travel-alert-on")).toBeTruthy();
  });

  const OFF: TravelPrefs = { on: false, home: null, notified: false, ask: false, askedId: "", askedAt: 0, quietUntil: 0 };

  it("«هل أنت مسافر؟»: the app's airports and stations; a station needs a precise position", () => {
    const web = parsePlaces(readRepoJson("apps/web/public/data/travel-places.v1.json"));
    const airports = readRepoJson<{ airports: unknown[] }>("apps/mobile/assets/content/airports.v1.json").airports;
    const stations = readRepoJson<{ stations: unknown[] }>("apps/mobile/assets/content/stations.v1.json").stations;
    expect(web.length).toBe(airports.length + stations.length);
    expect(new Set(web.map((p) => p.kind))).toEqual(new Set(["a", "b", "p"]));
    // Cairo International (CAI), with an approximate position too.
    expect(placeAt(web, 30.1219, 31.4056, 2000)?.id).toBe("CAI");
    const list = parsePlaces({ places: [["s1", 30, 31, 0.25, "b"], ["bad", 1, 2]] });
    expect(list.length).toBe(1);
    expect(placeAt(list, 30.001, 31.001, 20)?.id).toBe("s1");
    expect(placeAt(list, 30.001, 31.001, 1500)).toBeNull();
    expect(placeAt(list, 30.01, 31.01, 20)).toBeNull();
  });

  it("asks once per place a day, and not for a few hours after «لا»", () => {
    const now = 1_000_000_000_000;
    expect(askDue(OFF, "s1", now)).toBe(false);
    const on = { ...OFF, ask: true };
    expect(askDue(on, "s1", now)).toBe(true);
    expect(askDue({ ...on, askedId: "s1", askedAt: now - 1000 }, "s1", now)).toBe(false);
    expect(askDue({ ...on, askedId: "s1", askedAt: now - PLACE_GAP_MS }, "s1", now)).toBe(true);
    expect(askDue({ ...on, askedId: "s1", askedAt: now - 1000 }, "s2", now)).toBe(true);
    expect(askDue({ ...on, quietUntil: now + 1 }, "s2", now)).toBe(false);
  });

  describe("the «هل أنت مسافر؟» bar", () => {
    const realFetch = global.fetch;
    let played = 0;
    beforeEach(() => {
      played = 0;
      Object.defineProperty(navigator, "permissions", {
        configurable: true,
        value: { query: () => Promise.resolve({ state: "granted" }) },
      });
      Object.defineProperty(navigator, "geolocation", {
        configurable: true,
        value: {
          getCurrentPosition: (ok: PositionCallback) =>
            ok({ coords: { latitude: 30.0005, longitude: 31.0005, accuracy: 15 } } as GeolocationPosition),
        },
      });
      global.fetch = vi.fn(() =>
        Promise.resolve({ ok: true, json: () => Promise.resolve({ places: [["s1", 30, 31, 0.25, "b"]] }) }),
      ) as unknown as typeof fetch;
      vi.spyOn(window.HTMLMediaElement.prototype, "play").mockImplementation(() => {
        played += 1;
        return Promise.resolve();
      });
      vi.spyOn(window.HTMLMediaElement.prototype, "pause").mockImplementation(() => undefined);
    });
    afterEach(() => {
      global.fetch = realFetch;
      vi.restoreAllMocks();
    });

    it("«نعم» plays the travel dua and shows its text", async () => {
      travelStore.set({ ...OFF, ask: true });
      render(<TravelBanner locale="ar" />);
      await waitFor(() => expect(screen.getByTestId("travel-ask")).toBeTruthy());
      expect(screen.getByTestId("travel-ask").textContent).toContain("هل أنت مسافر؟");
      expect(screen.getByTestId("travel-ask").textContent).toContain("موقف سفر");
      expect(travelStore.get().askedId).toBe("s1");
      await act(async () => fireEvent.click(screen.getByTestId("travel-ask-yes")));
      expect(played).toBe(1);
      expect(screen.getByTestId("travel-ask-dua").textContent).toBe(TRAVEL.duas[1]!.text);
      fireEvent.click(screen.getByTestId("travel-ask-stop"));
      expect(screen.queryByTestId("travel-ask")).toBeNull();
    });

    it("«لا» closes it and keeps quiet", async () => {
      travelStore.set({ ...OFF, ask: true });
      render(<TravelBanner locale="ar" />);
      await waitFor(() => expect(screen.getByTestId("travel-ask")).toBeTruthy());
      fireEvent.click(screen.getByTestId("travel-ask-no"));
      expect(screen.queryByTestId("travel-ask")).toBeNull();
      expect(travelStore.get().quietUntil).toBeGreaterThan(Date.now());
      expect(played).toBe(0);
    });

    it("stays away when off", async () => {
      travelStore.set(OFF);
      render(<TravelBanner locale="ar" />);
      await act(async () => Promise.resolve());
      expect(screen.queryByTestId("travel-ask")).toBeNull();
    });
  });
});
