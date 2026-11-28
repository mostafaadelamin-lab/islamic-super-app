import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { KidsView } from "@/components/KidsView";
import { LessonsView } from "@/components/LessonsView";
import { KIDS } from "@/lib/kids";
import { filterSeries, lessonsDoneStore, lessonsProgressStore, parseLessons, videosOf } from "@/lib/lessons";
import { readRepoJson } from "../repo";

const data = parseLessons(readRepoJson("content/lessons/dist/lessons.v1.json"));
const load = (): Promise<typeof data> => Promise.resolve(data);
const YT_ID = /^[\w-]{11}$/;

beforeEach(() => {
  window.location.hash = "";
  lessonsDoneStore.set([]);
  lessonsProgressStore.set({ last: {}, series: null, pos: {} });
});

describe("tajweed (owner 2026-11-28)", () => {
  it("adults: three audio series (Alaa Hamed's with his videos) and two YouTube-only series", () => {
    expect(filterSeries(data, null, "tajweed").map((s) => s.id)).toEqual([
      "tajweed-habba",
      "tajweed-alaa",
      "tajweed-ruzaiqi",
    ]);
    expect(videosOf(data, "tajweed").map((v) => v.id)).toEqual([
      "tajweed-azhar-rattil",
      "tajweed-salama-2min",
    ]);
    const alaa = data.series.find((s) => s.id === "tajweed-alaa")!;
    expect(alaa.episodes.every((e) => e.youtube && YT_ID.test(e.youtube) && e.url.endsWith(".mp3"))).toBe(
      true,
    );
    expect(data.videos.flatMap((v) => v.episodes).every((e) => YT_ID.test(e.youtube) && e.title)).toBe(true);
    expect(data.sheikhs.filter((s) => s.ar.includes("سويد"))).toEqual([]);
  });

  it("«افهم دينك»: the tajweed chip shows the video cards first; a video series opens its list and plays in place", async () => {
    render(<LessonsView locale="ar" loader={load} />);
    await userEvent.click(await screen.findByTestId("lessons-topic-tajweed"));
    const grid = screen.getByTestId("lessons-grid");
    const cards = [...grid.querySelectorAll("a")].map((a) => a.dataset.testid);
    expect(cards.slice(0, 2)).toEqual([
      "lessons-video-tajweed-azhar-rattil",
      "lessons-video-tajweed-salama-2min",
    ]);
    expect(cards).toContain("lessons-series-tajweed-habba");
    await userEvent.click(screen.getByTestId("lessons-video-tajweed-azhar-rattil"));
    expect(await screen.findByTestId("lessons-video-hero")).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("lesson-video-tajweed-azhar-rattil-2"));
    const frame = document.querySelector("iframe")!;
    expect(frame.src).toContain("youtube-nocookie.com/embed/T4_nBvLmKNQ");
    await userEvent.click(screen.getByTestId("lessons-back"));
    expect(await screen.findByTestId("lessons-grid")).toBeInTheDocument();
  });

  it("a lesson that is also on YouTube has a «watch» button beside listen / save", async () => {
    window.location.hash = "#tajweed-alaa";
    render(<LessonsView locale="ar" loader={load} />);
    await userEvent.click(await screen.findByTestId("lesson-watch-tajweed-alaa-1"));
    expect(document.querySelector("iframe")!.src).toContain("embed/exqxpd33s1Q");
    expect(screen.getByTestId("lesson-tajweed-alaa-1")).toBeInTheDocument();
    expect(screen.queryByTestId("lesson-watch-tajweed-habba-1")).toBeNull();
  });

  it("kids: «تعلّم التجويد» shows the cartoon (watch only) and «تحفة الأطفال» (listen + download, no watch)", async () => {
    expect(KIDS.series.find((s) => s.id === "kids-tuhfa")?.audio).toBe(true);
    render(<KidsView locale="ar" />);
    await userEvent.click(screen.getByTestId("kids-tab-tajweed"));
    expect(screen.getByText("تعلّم التجويد")).toBeInTheDocument();
    const cartoon = screen.getByTestId("kids-series-kids-tajweed-cartoon");
    expect(cartoon.querySelectorAll("li")).toHaveLength(30);
    const tuhfa = screen.getByTestId("kids-series-kids-tuhfa");
    const first = tuhfa.querySelector("li")!;
    expect(first.textContent).toContain("المقدّمة");
    expect(first.textContent).not.toContain("شاهد");
    expect(first.querySelector("a[download]")).not.toBeNull();
  });
});
