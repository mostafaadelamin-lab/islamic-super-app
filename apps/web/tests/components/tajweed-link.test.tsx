import { render, screen, waitFor } from "@testing-library/react";
import { LessonsView } from "@/components/LessonsView";
import { parseLessons } from "@/lib/lessons";
import { readRepoJson } from "../repo";

const data = parseLessons(readRepoJson("content/lessons/dist/lessons.v1.json"));

describe("«أحكام التلاوة والتجويد» link from the home Quran card (owner 2026-11-28)", () => {
  beforeEach(() => window.history.replaceState(null, "", "/ar/lessons/?topic=tajweed"));

  it("?topic=tajweed opens «افهم دينك» with the tajweed topic chosen", async () => {
    render(<LessonsView locale="ar" loader={async () => data} />);
    await waitFor(() =>
      expect(screen.getByTestId("lessons-topic-tajweed").getAttribute("aria-pressed")).toBe("true"),
    );
    expect(screen.getByTestId("lessons-video-tajweed-azhar-rattil")).toBeTruthy();
    expect(screen.queryByTestId("lessons-video-tajweed-salama-2min")).toBeTruthy();
  });

  it("an unknown topic shows every topic", async () => {
    window.history.replaceState(null, "", "/ar/lessons/?topic=nope");
    render(<LessonsView locale="ar" loader={async () => data} />);
    await waitFor(() =>
      expect(screen.getByTestId("lessons-topic-all").getAttribute("aria-pressed")).toBe("true"),
    );
  });
});
