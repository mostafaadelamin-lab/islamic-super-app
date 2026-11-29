import { describe, expect, it } from "vitest";
import { act, render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { AdhkarView } from "@/components/AdhkarView";
import { adhkarLookStore, dhikrShown, sanitizeLook } from "@/lib/adhkar-look";
import { ORNAMENT_IDS } from "@/lib/adhkar-ornaments";
import { adhkarViewStore } from "@/lib/dhikr-share";

const ITEMS = ["أَعُوذُ بِاللَّهِ ﴿اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ﴾", "رَضِيتُ بِاللَّهِ رَبًّا"];

describe("«إعدادات الأذكار» and listening in the page (owner 2026-11-27, same as the app)", () => {
  it("hiding tashkeel is display only; Quran verses keep theirs", () => {
    expect(dhikrShown(ITEMS[0]!, true)).toBe(ITEMS[0]);
    expect(dhikrShown(ITEMS[0]!, false)).toBe("أعوذ بالله ﴿اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ﴾");
  });

  it("the settings change the background, tashkeel and text size, kept", async () => {
    adhkarViewStore.set(() => ({ mode: "list" }));
    render(<AdhkarView locale="ar" items={ITEMS} />);
    await userEvent.click(screen.getByTestId("adhkar-settings-open"));
    expect(screen.getByTestId("adhkar-settings")).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("adhkar-bg-pick-azure"));
    expect(adhkarLookStore.get().bg).toBe("azure");
    expect(screen.getByTestId("adhkar-bg-azure")).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("adhkar-settings-tashkeel"));
    expect(adhkarLookStore.get().tashkeel).toBe(false);
    expect(screen.getAllByText("رضيت بالله ربا").length).toBeGreaterThan(0);
    act(() => adhkarLookStore.set((l) => ({ ...l, scale: 1.5 })));
    expect(screen.getByTestId("adhkar-bg-azure").getAttribute("style")).toContain("--dhikr-scale: 1.5");
    await userEvent.click(screen.getByTestId("adhkar-settings-close"));
    expect(screen.queryByTestId("adhkar-settings")).toBeNull();
    act(() => adhkarLookStore.set(() => adhkarLookStore.defaultValue));
  });

  it("the ornamented themes (owner 2026-11-29): «ذهبي رملي» by default, five to pick, their own page CSS", async () => {
    expect(adhkarLookStore.get().bg).toBe("gold");
    expect(sanitizeLook({}).bg).toBe("gold");
    expect(sanitizeLook({ bg: "" }).bg).toBe("");
    const { container } = render(<AdhkarView locale="ar" items={ITEMS} />);
    expect(screen.getByTestId("adhkar-bg-gold")).toBeInTheDocument();
    const css = container.querySelector("style")?.textContent ?? "";
    for (const id of ORNAMENT_IDS) {
      expect(css).toContain(`.adhkar-look.bg-${id} .counter`);
      expect(css).toContain(`.swatch.bg-${id}`);
    }
    await userEvent.click(screen.getByTestId("adhkar-settings-open"));
    const group = screen.getByTestId("adhkar-bg-ornamented");
    expect(group.querySelectorAll("button")).toHaveLength(5);
    expect(screen.getByText("كحلي مزخرف")).toBeInTheDocument();
    expect(group).toHaveClass("orn"); // the five share one row (owner 2026-11-29)
    expect(css).toContain(".bg-picks.orn { grid-template-columns: repeat(5");
    await userEvent.click(screen.getByTestId("adhkar-bg-pick-indigo"));
    expect(screen.getByTestId("adhkar-bg-indigo")).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("adhkar-bg-pick-app"));
    expect(adhkarLookStore.get().bg).toBe("");
    // «تم» at the bottom closes the sheet (owner 2026-11-29: there was no confirm/close down there).
    await userEvent.click(screen.getByTestId("adhkar-settings-done"));
    expect(screen.queryByTestId("adhkar-settings")).not.toBeInTheDocument();
    act(() => adhkarLookStore.set(() => adhkarLookStore.defaultValue));
  });

  it("«استمع للأذكار كاملة» plays Alafasy's recording right in the page", async () => {
    render(<AdhkarView locale="ar" items={ITEMS} />);
    expect(screen.queryByTestId("alafasy-audio")).toBeNull();
    await userEvent.click(screen.getByTestId("alafasy-listen"));
    const audio = screen.getByTestId("alafasy-audio");
    expect(audio.getAttribute("src")).toMatch(/adhkar_(morning|evening)_alafasy\.mp3$/);
  });
});
