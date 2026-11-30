import { fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { PlayerBar } from "@/components/PlayerBar";
import { player, type PlayerState } from "@/lib/audio-player";
import { playerMinStore } from "@/lib/player-dock";

vi.mock("next/navigation", () => ({ usePathname: () => "/ar/more/" }));

describe("bottom recitation player (owner 2026-11-15)", () => {
  afterEach(() => vi.restoreAllMocks());

  it("its title takes you back to the Mushaf page at the ayah being recited", () => {
    const st: PlayerState = {
      queue: [{ kind: "ayah", s: 2, a: 255 }],
      cursor: { index: 0, plays: 0 },
      status: "playing",
      error: null,
      src: null,
    };
    vi.spyOn(player, "get").mockReturnValue(st);
    render(<PlayerBar locale="ar" />);
    const link = screen.getByTestId("player-open");
    expect(link.getAttribute("href")).toMatch(/\/ar\/page\/42\/?#a-2-255$/);
    expect(link.getAttribute("title")).toBe("افتح المصحف عند الآية التي تُتلى");
  });
});

describe("slide the bottom player down while browsing (owner 2026-11-30)", () => {
  const st: PlayerState = {
    queue: [{ kind: "ayah", s: 1, a: 1 }],
    cursor: { index: 0, plays: 0 },
    status: "playing",
    error: null,
    src: null,
  };
  afterEach(() => {
    vi.restoreAllMocks();
    playerMinStore.set(() => false);
  });

  it("the handle folds it to one row (play/pause + ✕ stay) and brings it back", () => {
    vi.spyOn(player, "get").mockReturnValue(st);
    render(<PlayerBar locale="ar" />);
    const handle = screen.getByTestId("player-handle");
    expect(handle.getAttribute("aria-label")).toBe("تصغير المشغّل");
    expect(screen.getByTestId("player-reciter")).toBeTruthy();
    fireEvent.click(handle);
    expect(screen.getByTestId("player").getAttribute("data-min")).toBe("true");
    expect(screen.queryByTestId("player-reciter")).toBeNull();
    expect(screen.getByTestId("player-toggle")).toBeTruthy();
    expect(screen.getByTestId("player-stop")).toBeTruthy();
    expect(screen.getByTestId("player-handle").getAttribute("aria-label")).toBe("تكبير المشغّل");
    fireEvent.click(screen.getByTestId("player-handle"));
    expect(screen.getByTestId("player").getAttribute("data-min")).toBeNull();
  });

  it("dragging the bar down folds it, dragging up opens it", () => {
    vi.spyOn(player, "get").mockReturnValue(st);
    render(<PlayerBar locale="ar" />);
    const bar = screen.getByTestId("player");
    fireEvent.pointerDown(bar, { clientY: 100 });
    fireEvent.pointerUp(bar, { clientY: 160 });
    expect(bar.getAttribute("data-min")).toBe("true");
    fireEvent.pointerDown(bar, { clientY: 160 });
    fireEvent.pointerUp(bar, { clientY: 100 });
    expect(bar.getAttribute("data-min")).toBeNull();
  });
});
