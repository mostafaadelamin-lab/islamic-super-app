import { describe, expect, it } from "vitest";
import { render, screen, act } from "@testing-library/react";
import { AdhkarHub } from "@/components/AdhkarHub";
import { HisnIndex } from "@/components/HisnIndex";

describe("AdhkarHub (the app's adhkar page)", () => {
  it("is a clean index (owner 2026-11-29): morning / evening first, then one card per part, no Hisn duplicates", () => {
    render(<AdhkarHub locale="ar" />);
    for (const s of ["morning", "evening"]) {
      expect(screen.getByTestId(`adhkar-open-${s}`).getAttribute("href")).toBe(`/ar/adhkar/sessions/#${s}`);
    }
    expect(screen.getByTestId("adhkar-hub-hisn").getAttribute("href")).toBe("/ar/hisn/");
    expect(screen.getByTestId("adhkar-hub-tasbih").getAttribute("href")).toBe("/ar/tasbih/");
    expect(screen.getByTestId("adhkar-hub-ruqyah").getAttribute("href")).toBe("/ar/ruqyah/");
    expect(screen.getByTestId("adhkar-hub-kids/ruqyah").getAttribute("href")).toBe("/ar/kids/ruqyah/");
    expect(screen.getByTestId("open-dhikr-reminders").getAttribute("href")).toBe("/ar/adhkar/reminders/");
    // The recording plays inside the morning / evening adhkar of the moment.
    expect(screen.getByTestId("adhkar-audio").getAttribute("href")).toBe("/ar/adhkar/sessions/#now-listen");
    expect(screen.getByText(/مشاري راشد العفاسي/)).toBeInTheDocument();
    expect(screen.queryByText("الأذكار اليومية")).toBeNull();
    expect(screen.queryByText("الأدعية")).toBeNull();
  });

  it("Hisn al-Muslim groups its categories into the daily adhkar and the duas", () => {
    render(
      <HisnIndex
        locale="ar"
        chapters={[
          { id: 3, title: "أذكار الاستيقاظ" },
          { id: 40, title: "دعاء السفر" },
        ]}
        sections={[
          { id: "sleep", chapters: [3] },
          { id: "travel", chapters: [40] },
        ]}
      />,
    );
    expect(screen.getByText("الأذكار اليومية")).toBeInTheDocument();
    expect(screen.getByText("الأدعية")).toBeInTheDocument();
    act(() => screen.getByTestId("hisn-section-travel").click());
    expect(screen.queryByText("أذكار الاستيقاظ")).toBeNull();
    expect(screen.getByText("دعاء السفر")).toBeInTheDocument();
    act(() => screen.getByTestId("hisn-section-all").click());
    expect(screen.getByText("أذكار الاستيقاظ")).toBeInTheDocument();
  });

  it("Hisn al-Muslim opens the section named in the URL hash", () => {
    window.location.hash = "#sleep";
    render(
      <HisnIndex
        locale="ar"
        chapters={[
          { id: 3, title: "أذكار الاستيقاظ" },
          { id: 40, title: "دعاء السفر" },
        ]}
        sections={[
          { id: "sleep", chapters: [3] },
          { id: "travel", chapters: [40] },
        ]}
      />,
    );
    expect(screen.getByTestId("hisn-section-sleep").getAttribute("aria-pressed")).toBe("true");
    expect(screen.queryByText("دعاء السفر")).toBeNull();
    act(() => {
      window.location.hash = "#travel";
      window.dispatchEvent(new HashChangeEvent("hashchange"));
    });
    expect(screen.getByText("دعاء السفر")).toBeInTheDocument();
    window.location.hash = "";
  });
});
