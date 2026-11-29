import { fireEvent, render, screen, within } from "@testing-library/react";
import RukhasPage from "@/app/[locale]/rukhas/page";
import RukhasTopicPage, { generateStaticParams } from "@/app/[locale]/rukhas/[topic]/page";
import { SECTIONS } from "@/components/SectionTiles";
import { SITE_GROUPS } from "@/lib/site-map";
import { ALL_TOPICS, CATEGORIES, nextTopic, readRecent, shareText, topicById } from "@/lib/rukhas";
import { readRepoJson } from "../repo";

const params = <T extends object>(p: T): Promise<T> => Promise.resolve(p);

describe("«الرُّخَص الشرعية» (owner 2026-11-29)", () => {
  it("is the app's own file: the same sections and fatwas, all Ibn Baz's from binbaz.org.sa", () => {
    const app = readRepoJson<{ sections: { id: string }[] }>("apps/mobile/assets/content/rukhas.v1.json");
    expect(CATEGORIES.map((s) => s.id)).toEqual(["travel", "prayer", "fasting"]);
    expect(app.sections.map((s) => s.id)).toEqual(["travel", "prayer", "fasting", "general"]);
    const fatwas = ALL_TOPICS.flatMap((t) => t.fatwas);
    expect(fatwas.length).toBeGreaterThanOrEqual(50);
    for (const f of fatwas) {
      expect(f.url.startsWith(`https://binbaz.org.sa/fatwas/${f.id}/`)).toBe(true);
      if (f.audio) expect(f.audio.startsWith("https://files.zadapps.info/binbaz.org.sa/")).toBe(true);
    }
    expect(generateStaticParams().map((p) => p.topic)).toEqual(ALL_TOPICS.map((t) => t.id));
  });

  it("is listed with the library sections of the site", () => {
    expect(SECTIONS.some((s) => s.path === "rukhas")).toBe(true);
    expect(SITE_GROUPS.find((g) => g.path === "hadith")!.items).toContain("rukhas");
  });

  it("hub: the intro card opens the general page; every category lists its topics", async () => {
    render(await RukhasPage({ params: params({ locale: "ar" }) }));
    expect(screen.getByRole("heading", { level: 1 })).toHaveTextContent("الرُّخَص الشرعية");
    expect(screen.getByTestId("rukhas-intro")).toHaveAttribute("href", "/ar/rukhas/taking/");
    const travel = screen.getByTestId("rukhas-section-travel");
    expect(within(travel).getByTestId("rukhas-topic-qasr")).toHaveAttribute("href", "/ar/rukhas/qasr/");
    expect(
      within(screen.getByTestId("rukhas-section-fasting")).getByTestId("rukhas-topic-pregnant"),
    ).toBeVisible();
  });

  it("topic: every fatwa in full with the sheikh's recording, the source and the next topic; recorded as read", async () => {
    const qasr = topicById("qasr")!;
    render(await RukhasTopicPage({ params: params({ locale: "ar", topic: "qasr" }) }));
    expect(screen.getByTestId("rukhas-topic-title")).toHaveTextContent(qasr.titleAr);
    for (const f of qasr.fatwas) {
      const card = screen.getByTestId(`fatwa-${f.id}`);
      expect(card).toHaveTextContent(f.title);
      expect(within(card).getByTestId(`fatwa-${f.id}-source`)).toHaveAttribute("href", f.url);
      if (f.audio) expect(card.querySelector("audio")).toHaveAttribute("src", f.audio);
    }
    expect(screen.getByTestId("rukhas-chip-travel")).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByTestId("rukhas-next")).toHaveTextContent(`التالي: ${nextTopic("qasr")!.titleAr}`);
    expect(readRecent()).toEqual(["qasr"]);
  });

  it("share copies the question, the answer and the link when there is no share sheet", async () => {
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, "clipboard", { value: { writeText }, configurable: true });
    const f = topicById("jam")!.fatwas[0]!;
    render(await RukhasTopicPage({ params: params({ locale: "ar", topic: "jam" }) }));
    fireEvent.click(screen.getByTestId(`fatwa-${f.id}-share`));
    expect(await screen.findByRole("status")).toBeInTheDocument();
    expect(writeText).toHaveBeenCalledWith(shareText(f));
    expect(shareText(f)).toContain(f.url);
  });
});
