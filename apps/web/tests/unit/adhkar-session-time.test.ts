import { describe, expect, it } from "vitest";
import { sessionByPrayer } from "@/lib/adhkar";

describe("صباح / مساء by the prayer times (owner 2026-11-29)", () => {
  const at = (h: number, m = 0): Date => new Date(2026, 10, 29, h, m);
  const fajr = at(5, 10);
  const asr = at(15, 20);
  it("morning from Fajr until Asr, evening from Asr until the next Fajr", () => {
    expect(sessionByPrayer(at(5, 10), fajr, asr)).toBe("morning");
    expect(sessionByPrayer(at(12), fajr, asr)).toBe("morning");
    expect(sessionByPrayer(at(15, 19), fajr, asr)).toBe("morning");
    expect(sessionByPrayer(at(15, 20), fajr, asr)).toBe("evening");
    expect(sessionByPrayer(at(23), fajr, asr)).toBe("evening");
    expect(sessionByPrayer(at(4), fajr, asr)).toBe("evening");
  });
});
