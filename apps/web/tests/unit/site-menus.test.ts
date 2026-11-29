import { readFileSync } from "node:fs";
import { join } from "node:path";
import { SITE_GROUPS, groupSegments, isFileItem, itemHref, sectionOf } from "@/lib/site-map";

/**
 * Owner 2026-11-29: each header menu lists everything its section page holds, e.g. «أحكام التلاوة والتجويد»
 * under «القرآن الكريم» and «تعلّم التجويد» under «علّم طفلك».
 */
const items = (path: string): readonly string[] => SITE_GROUPS.find((g) => g.path === path)?.items ?? [];
const SRC = join(__dirname, "../../src");
const read = (rel: string): string => readFileSync(join(SRC, rel), "utf8");

describe("site menus match their section pages", () => {
  it("Quran lists the tajweed lessons, linked to the tajweed topic", () => {
    expect(items("quran")).toContain("quran-tajweed");
    expect(itemHref("ar", "quran-tajweed").endsWith("/lessons/?topic=tajweed")).toBe(true);
  });

  it("Kids lists «تعلّم التجويد» right after the teaching Mushaf", () => {
    const k = items("kids");
    expect(k.indexOf("kids-tajweed")).toBe(k.indexOf("kids-teacher") + 1);
    expect(itemHref("ar", "kids-tajweed").endsWith("/kids/#tajweed")).toBe(true);
  });

  it("Prayer, adhkar and about list the parts of their pages", () => {
    expect(items("prayer")).toEqual(
      expect.arrayContaining(["prayer-month", "prayer-settings", "adhan", "qibla", "mosques", "tracker"]),
    );
    expect(items("adhkar")).toEqual(
      expect.arrayContaining(["adhkar-sessions", "adhkar-listen", "adhkar-daily", "adhkar-duas", "hisn"]),
    );
    expect(items("about")).toEqual(
      expect.arrayContaining(["about", "about-privacy", "help", "help-contact", "settings"]),
    );
    expect(groupSegments(SITE_GROUPS.find((g) => g.path === "adhkar")!)).toContain("adhkar");
  });

  it("static pages are plain links with the right address", () => {
    expect(isFileItem("about-privacy")).toBe(true);
    expect(itemHref("ar", "about-privacy")).toBe("/privacy-policy.html");
    expect(isFileItem("help-contact")).toBe(false);
  });

  it("every menu entry has a title and every anchor exists on its page", () => {
    const anchors: Record<string, string> = {
      "adhkar-daily": "components/HisnIndex.tsx",
      "adhkar-duas": "components/HisnIndex.tsx",
      "adhkar-listen": "components/AdhkarHub.tsx",
      travel: "app/[locale]/adhkar/page.tsx",
      month: "components/PrayerMonth.tsx",
      "prayer-settings": "components/PrayerView.tsx",
      adhan: "components/AdhanAlerts.tsx",
      ihram: "app/[locale]/hajj/page.tsx",
      hajj: "app/[locale]/hajj/page.tsx",
      madinah: "app/[locale]/hajj/page.tsx",
      dalil: "components/OfficialHajjGuide.tsx",
      crowd: "components/HajjServices.tsx",
      live: "components/HajjServices.tsx",
      contact: "app/[locale]/help/page.tsx",
    };
    for (const g of SITE_GROUPS) {
      for (const p of g.items) {
        expect(sectionOf(p).title).toBeTruthy();
        const hash = itemHref("ar", p).split("#")[1];
        if (!hash || isFileItem(p) || p.startsWith("kids-")) continue;
        expect(anchors[hash], `${p} → #${hash}`).toBeDefined();
        // A literal id, or a heading id given as `anchor` in a list (HisnIndex's two groups).
        const src = read(anchors[hash]!);
        expect(src.includes(`id="${hash}"`) || src.includes(`anchor: "${hash}"`), `${p} → #${hash}`).toBe(true);
      }
    }
  });
});
