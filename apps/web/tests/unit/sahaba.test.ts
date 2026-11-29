import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { byId, inGroup, ofDay, parseSahaba, plain } from "@/lib/sahaba";
import { bookById } from "@/lib/kids-learn";
import { HERO_BOOK_IDS } from "@/lib/sahaba";
import { SITE_GROUPS } from "@/lib/site-map";

const cat = parseSahaba(JSON.parse(readFileSync(join(__dirname, "../../public/data/sahaba-1.json"), "utf8")));
const bare = (s: string): string => s.replace(/[ً-ْٰـ]/g, "");

describe("«الصحابة والقصص»", () => {
  it("has the seven doors and the Ten in order", () => {
    expect(cat.groups.map((g) => g.id)).toEqual([
      "ten",
      "sahaba",
      "women",
      "tabiin",
      "prophets",
      "seerah",
      "sunnah",
    ]);
    expect(inGroup(cat, "ten").map((s) => s.id)[0]).toBe("abu-bakr");
    expect(inGroup(cat, "ten")).toHaveLength(10);
    expect(cat.stories.length).toBeGreaterThanOrEqual(160);
  });

  it("quotes every quiz answer from the story's own text", () => {
    const items = [...cat.stories, ...cat.sunnah].filter((x) => x.quiz);
    expect(items.length).toBeGreaterThanOrEqual(25);
    items.forEach((x) => {
      const text = bare(
        x.kind === "story" ? x.paras.map((p) => plain(p.t)).join("\n") : x.kind === "sunnah" ? x.hadith : "",
      );
      x.quiz!.items.forEach((q) => {
        const proof = bare(q.proof).replace(/^… /, "").replace(/ …$/, "").trim();
        expect(text.includes(proof), `${x.id}: ${q.proof}`).toBe(true);
      });
    });
  });

  it("picks one story a day, a different one each day", () => {
    const a = ofDay(cat, new Date(2026, 11, 1, 6));
    expect(ofDay(cat, new Date(2026, 11, 1, 23))?.id).toBe(a?.id);
    const week = new Set([1, 2, 3, 4, 5, 6, 7].map((d) => ofDay(cat, new Date(2026, 11, d))?.id));
    expect(week.size).toBe(7);
    expect(byId(cat, a!.id)).toBeDefined();
  });

  it("is in the menus (library + kids) and the heroes' books are on the shelf", () => {
    const items = SITE_GROUPS.flatMap((g) => g.items);
    expect(items).toContain("sahaba");
    expect(items).toContain("kids-heroes");
    HERO_BOOK_IDS.forEach((id) => expect(bookById(id), String(id)).toBeDefined());
  });
});
