import { fireEvent, render, screen } from "@testing-library/react";
import TravelerPage from "@/app/[locale]/rukhas/traveler/page";
import { TravelDuaCard } from "@/components/TravelClient";
import { ALL_TOPICS, topicById } from "@/lib/rukhas";
import { RESET_KM, TRAVEL, distanceKm, travelStore, tripStep } from "@/lib/travel";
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
    travelStore.set({ on: false, home: null, notified: false });
    render(await TravelerPage({ params: params({ locale: "ar" }) }));
    expect(screen.getByTestId("traveler-hadith").textContent).toContain(TRAVEL.hadith.text);
    for (const id of TRAVEL.explain) expect(screen.getByTestId(`fatwa-${id}`)).toBeTruthy();
    expect(screen.getByTestId("traveler-topics").querySelectorAll("a").length).toBe(TRAVEL.topics.length);
    expect(screen.getByTestId("travel-alert-on")).toBeTruthy();
  });
});
