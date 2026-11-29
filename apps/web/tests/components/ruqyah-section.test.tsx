vi.mock("server-only", () => ({}));
import { fireEvent, render, screen } from "@testing-library/react";
import RuqyahPage from "@/app/[locale]/ruqyah/page";
import RuqyahItemPage, { generateStaticParams } from "@/app/[locale]/ruqyah/[id]/page";
import { SITE_GROUPS } from "@/lib/site-map";
import { RUQYAH, ruqyahPages } from "@/lib/ruqyah";
import { readRepoJson } from "../repo";

const params = <T extends object>(p: T): Promise<T> => Promise.resolve(p);

describe("«الرقية الشرعية» section (owner 2026-11-29)", () => {
  it("is the app's own file: 37 kinds of Sheikh al-Habashi, recordings on rattilwasalli.com", () => {
    const app = readRepoJson<{ types: { id: string }[] }>("apps/mobile/assets/content/ruqyah.v1.json");
    expect(RUQYAH.types.map((t) => t.id)).toEqual(app.types.map((t) => t.id));
    expect(RUQYAH.types).toHaveLength(37);
    for (const p of ruqyahPages()) {
      if (p.audio) expect(p.audio.url.startsWith("https://rattilwasalli.com/ruqyah-audio/")).toBe(true);
    }
    const ids = generateStaticParams().map((p) => p.id);
    for (const id of ["short", "full", "ibn-baz", "jamia", "sihr-steps", "kids-short", "kids-full"]) {
      expect(ids).toContain(id);
    }
  });

  it("has its own menu with every sub-section", () => {
    const g = SITE_GROUPS.find((x) => x.path === "ruqyah")!;
    expect(g.items).toEqual(expect.arrayContaining(["ruqyah-short", "ruqyah-full", "ruqyah-types", "ruqyah-kids-full"]));
  });

  it("hub: evidence, then the short and full ruqyah cards", async () => {
    render(await RuqyahPage({ params: params({ locale: "ar" }) }));
    expect(screen.getByTestId("rq-evidence")).toHaveTextContent("مسلم");
    expect(screen.getByTestId("rq-main-short")).toHaveAttribute("href", "/ar/ruqyah/short/");
    expect(screen.getByTestId("rq-main-full")).toHaveAttribute("href", "/ar/ruqyah/full/");
  });

  it("a repeated item counts down: the kids' Mu'awwidhat ×3", async () => {
    render(await RuqyahItemPage({ params: params({ locale: "ar", id: "kids-short" }) }));
    const counter = screen.getAllByTestId(/^ruqyah-count-/)[0]!;
    for (let i = 0; i < 3; i++) fireEvent.click(counter);
    expect(counter).toBeDisabled();
    expect(counter).toHaveTextContent("٣ / ٣");
  });
});
