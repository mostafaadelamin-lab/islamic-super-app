"use client";
import { useCallback, useEffect, useLayoutEffect, useRef, useState, type CSSProperties, type ReactNode } from "react";
import { type Locale } from "@/lib/i18n";
import { localizeDigits } from "@/lib/digits";
import { useStore } from "@/hooks/useStore";
import {
  inGroup,
  sahabaLastStore,
  sahabaPageStore,
  setStoryPage,
  type SahabaCatalog,
  type SahabaGroup,
  type SahabaItem,
} from "@/lib/sahaba";
import { Icon } from "./Icon";
import { sahabaStr } from "./sahaba-strings";

/**
 * «الصحابة والقصص» as books (owner 2026-11-30, «اكنه كتاب»): the shelf of the seven doors, each door's
 * cover and contents page, and the reader that lays a story out in pages (two side by side on a wide
 * screen) and turns them like an Arabic book.
 */

/** Cover colours (spine shade, face) of each door. */
const COVERS: Record<string, [string, string]> = {
  ten: ["#4a200e", "#7a3b1e"],
  sahaba: ["#173327", "#2f5a46"],
  women: ["#46182a", "#7a2f4a"],
  tabiin: ["#182c40", "#30506e"],
  prophets: ["#3e330e", "#6b5a1e"],
  seerah: ["#341e0a", "#5e3a1a"],
  sunnah: ["#22253f", "#41456e"],
};
const DEFAULT_COVER: [string, string] = ["#341e0a", "#5e3a1a"];
const coverOf = (group: string): [string, string] => COVERS[group] ?? DEFAULT_COVER;
const coverStyle = (group: string): CSSProperties => {
  const [spine, face] = coverOf(group);
  return { background: `linear-gradient(90deg, ${spine} 0, ${face} 14%, ${face} 86%, ${spine} 100%)` };
};
const PERCENT = 100;

export function BookCover({ group, title, count }: { group: string; title: string; count?: string }) {
  return (
    <span className="sh-cover" style={coverStyle(group)}>
      <span className="sh-cover-frame" />
      <span className="sh-cover-star">✦</span>
      <strong>{title}</strong>
      {count ? <small>{count}</small> : null}
    </span>
  );
}

/** The library: seven books of one size on wooden shelves, with how much of each was read. */
export function Shelf({
  locale,
  cat,
  read,
  onOpen,
}: {
  locale: Locale;
  cat: SahabaCatalog;
  read: string[];
  onOpen: (group: string) => void;
}) {
  const s = sahabaStr(locale);
  const n = (v: number): string => localizeDigits(v, locale);
  const ar = locale === "ar";
  return (
    <div className="sh-shelf" data-testid="sahaba-doors">
      {cat.groups.map((g) => {
        const items = inGroup(cat, g.id);
        const audio = items.filter((x) => x.audio.length).length;
        const done = items.filter((x) => read.includes(x.id)).length;
        const pct = items.length ? Math.round((done * PERCENT) / items.length) : 0;
        return (
          <button
            key={g.id}
            type="button"
            className="sh-book-btn"
            data-testid={`sahaba-door-${g.id}`}
            onClick={() => onOpen(g.id)}
          >
            <BookCover group={g.id} title={ar ? g.ar : g.en} count={s.count(n(items.length))} />
            <span className="sh-book-meta">
              {[s.count(n(items.length)), audio ? `🎧 ${n(audio)}` : ""].filter(Boolean).join(" · ")}
            </span>
            <span className="sh-progress" aria-hidden="true">
              <i style={{ width: `${pct}%` }} />
            </span>
            <span className="sh-book-read">{done ? s.shelfRead(n(done)) : s.notStarted}</span>
          </button>
        );
      })}
    </div>
  );
}

/** «أكمل القراءة»: the story read last, at the page it was left on. */
export function ContinueCard({
  locale,
  cat,
  byId,
  onOpen,
}: {
  locale: Locale;
  cat: SahabaCatalog;
  byId: (id: string) => SahabaItem | undefined;
  onOpen: (id: string) => void;
}) {
  const s = sahabaStr(locale);
  const last = useStore(sahabaLastStore);
  const pages = useStore(sahabaPageStore);
  const item = last ? byId(last) : undefined;
  if (!item || !cat.groups.length) return null;
  const [spine, face] = coverOf(item.group);
  return (
    <button type="button" className="sh-continue" data-testid="sahaba-continue" onClick={() => onOpen(item.id)}>
      <span className="sh-mini" style={{ background: `linear-gradient(90deg, ${spine}, ${face})` }} />
      <span className="tile-text">
        <span className="muted small">{s.continueReading}</span>
        <strong className="sh-bookface">{item.ar}</strong>
      </span>
      <span className="muted small">{s.pageN(localizeDigits((pages[item.id] ?? 0) + 1, locale))}</span>
    </button>
  );
}

/** A door as a book: cover with «ابدأ/أكمل القراءة», then its contents page. */
export function Contents({
  locale,
  group,
  items,
  read,
  note,
  extra,
  onOpen,
}: {
  locale: Locale;
  group: SahabaGroup;
  items: SahabaItem[];
  read: string[];
  note?: string;
  extra?: ReactNode;
  onOpen: (id: string) => void;
}) {
  const s = sahabaStr(locale);
  const n = (v: number): string => localizeDigits(v, locale);
  const last = useStore(sahabaLastStore);
  const title = locale === "ar" ? group.ar : group.en;
  const done = items.filter((x) => read.includes(x.id)).length;
  const audio = items.filter((x) => x.audio.length).length;
  const resume = items.find((x) => x.id === last);
  const start = resume ?? items.find((x) => !read.includes(x.id)) ?? items[0];
  return (
    <>
      <div className="sh-book-head">
        <span className="sh-book-head-cover">
          <BookCover group={group.id} title={title} />
        </span>
        <div>
          <h2 className="sh-bookface">{title}</h2>
          <p className="muted small">
            {[s.count(n(items.length)), audio ? s.audioCount(n(audio)) : ""].filter(Boolean).join(" · ")}
          </p>
          <p className="small sh-green">{s.readOfTotal(n(done), n(items.length))}</p>
          {start ? (
            <button
              type="button"
              className="btn sh-gold-btn"
              data-testid="sahaba-book-start"
              onClick={() => onOpen(start.id)}
            >
              <Icon name="openBook" /> {resume || done ? s.continueReading : s.startReading}
            </button>
          ) : null}
        </div>
      </div>
      {note ? <p className="muted small">{note}</p> : null}
      {extra}
      <div className="sh-toc-paper">
        <div className="sh-band">{s.contents}</div>
        <p className="row small sh-gap sh-center">
          <span className="sh-b sh-b-read">{s.bRead}</span>
          <span className="sh-b sh-b-audio">{s.bAudio}</span>
          <span className="sh-b sh-b-done">{s.bDone}</span>
        </p>
        <ol className="sh-toc" data-testid="sahaba-list">
          {items.map((x, k) => {
            const isRead = read.includes(x.id);
            return (
              <li key={x.id}>
                <button type="button" data-testid={`sahaba-item-${x.id}`} onClick={() => onOpen(x.id)}>
                  <span className="sh-toc-n">{n(k + 1)}</span>
                  <span className="sh-toc-t">
                    <span className="sh-bookface">{x.ar}</span>
                    {x.sub ? <small>{x.sub}</small> : null}
                  </span>
                  <span className="sh-toc-dots" />
                  {x.audio.length ? <Icon name="headphones" size={14} /> : null}
                  {x.kind === "story" && x.page ? <span className="sh-toc-pg">{n(x.page)}</span> : null}
                  <span className="sh-toc-done">{isRead ? <Icon name="check" size={16} /> : null}</span>
                </button>
              </li>
            );
          })}
        </ol>
      </div>
    </>
  );
}

/** A horizontal swipe longer than this turns the page. */
const SWIPE_PX = 50;
/** Room left between the site header and the top of the page. */
const HEAD_GAP_PX = 8;

/** Brings the whole page and its page bar into view, just under the site's header. */
function fitInView(paper: HTMLElement | null, bar: HTMLElement | null): void {
  if (!paper || !bar) return;
  const head = document.querySelector("header")?.getBoundingClientRect().bottom ?? 0;
  const top = paper.getBoundingClientRect().top;
  const bottom = bar.getBoundingClientRect().bottom;
  if (top >= head && bottom <= window.innerHeight) return;
  window.scrollTo?.({ top: window.scrollY + top - head - HEAD_GAP_PX });
}

/**
 * The story laid out in pages: CSS columns of the paper's height, one column per page (two on a wide
 * screen), moved a spread at a time. Next is to the left in Arabic: a swipe to the right or ← turns on.
 * After the last page comes [end] (✓ read, quiz, listen, source, next story).
 */
export function BookReader({
  locale,
  id,
  source,
  end,
  onEnd,
  children,
}: {
  locale: Locale;
  id: string;
  source: string;
  end: ReactNode;
  onEnd: () => void;
  children: ReactNode;
}) {
  const s = sahabaStr(locale);
  const n = (v: number): string => localizeDigits(v, locale);
  const flow = useRef<HTMLDivElement>(null);
  const paperRef = useRef<HTMLDivElement>(null);
  const barRef = useRef<HTMLDivElement>(null);
  const [pages, setPages] = useState(1);
  const [cols, setCols] = useState(1);
  const [page, setPage] = useState(() => sahabaPageStore.get()[id] ?? 0);
  const touch = useRef<number | null>(null);
  const atEnd = page >= pages;

  const measure = useCallback((): void => {
    const el = flow.current;
    if (!el) return;
    const css = getComputedStyle(el);
    const c = Math.max(1, Number.parseInt(css.columnCount, 10) || 1);
    const gap = Number.parseFloat(css.columnGap) || 0;
    const pageW = (el.clientWidth - gap * (c - 1)) / c;
    const total = Math.max(1, Math.round((el.scrollWidth + gap) / (pageW + gap)));
    setCols(c);
    setPages(total);
  }, []);

  useEffect(() => {
    measure();
    const el = flow.current;
    const ro = typeof ResizeObserver === "undefined" ? null : new ResizeObserver(measure);
    if (el && ro) ro.observe(el);
    const fontsReady = async (): Promise<void> => {
      await document.fonts?.ready;
      measure();
    };
    void fontsReady();
    return () => ro?.disconnect();
  }, [measure]);

  useEffect(() => {
    fitInView(paperRef.current, barRef.current);
  }, [id, page]);

  // A saved page beyond this layout (another screen size) starts the story over.
  useEffect(() => {
    if (page > pages) setPage(0);
  }, [page, pages]);

  useLayoutEffect(() => {
    const el = flow.current;
    if (!el || atEnd) return;
    const gap = Number.parseFloat(getComputedStyle(el).columnGap) || 0;
    const rtl = getComputedStyle(el).direction === "rtl";
    const spread = Math.floor(page / cols);
    el.scrollLeft = (rtl ? -1 : 1) * spread * (el.clientWidth + gap);
  }, [page, cols, pages, atEnd]);

  const go = useCallback(
    (to: number): void => {
      const p = Math.max(0, Math.min(pages, to));
      setPage(p);
      setStoryPage(id, p);
      if (p >= pages) onEnd();
    },
    [id, pages, onEnd],
  );
  const next = (): void => go(Math.floor(page / cols) * cols + cols);
  const prev = (): void => go(atEnd ? pages - 1 - ((pages - 1) % cols) : Math.floor(page / cols) * cols - cols);

  useEffect(() => {
    const onKey = (e: KeyboardEvent): void => {
      const t = e.target as HTMLElement | null;
      if (t && (t.tagName === "INPUT" || t.tagName === "TEXTAREA")) return;
      const rtl = document.documentElement.dir === "rtl";
      if (e.key === (rtl ? "ArrowLeft" : "ArrowRight")) next();
      if (e.key === (rtl ? "ArrowRight" : "ArrowLeft")) prev();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  });

  const first = Math.floor(page / cols) * cols;
  const lastShown = Math.min(pages, first + cols);
  const label = cols > 1 && lastShown > first + 1 ? `${n(first + 1)}–${n(lastShown)}` : n(first + 1);
  return (
    <div className="sh-reader" data-testid="sahaba-read">
      <div
        ref={paperRef}
        className="sh-paper"
        onTouchStart={(e) => {
          touch.current = e.touches[0]?.clientX ?? null;
        }}
        onTouchEnd={(e) => {
          const x0 = touch.current;
          const x1 = e.changedTouches[0]?.clientX;
          touch.current = null;
          if (x0 === null || x1 === undefined || Math.abs(x1 - x0) < SWIPE_PX) return;
          const rtl = document.documentElement.dir === "rtl";
          const toNext = rtl ? x1 > x0 : x1 < x0;
          if (toNext) next();
          else prev();
        }}
      >
        <div className="sh-flow" ref={flow} aria-hidden={atEnd} style={atEnd ? { visibility: "hidden" } : undefined}>
          {children}
        </div>
        {atEnd ? (
          <div className="sh-endpage" data-testid="sahaba-end">
            {end}
          </div>
        ) : null}
      </div>
      <div className="sh-pagebar" ref={barRef}>
        <button
          type="button"
          className="sh-turn"
          aria-label={s.prevPage}
          title={s.prevPage}
          data-testid="sahaba-page-prev"
          disabled={page <= 0}
          onClick={prev}
        >
          <Icon name={locale === "ar" ? "chevronForward" : "chevron"} />
        </button>
        <span className="sh-pagebar-src">{source}</span>
        <span className="sh-bookface" data-testid="sahaba-page-label">
          {atEnd ? s.theEnd : s.pageOf(label, n(pages))}
        </span>
        <button
          type="button"
          className="sh-turn"
          aria-label={s.nextPage}
          title={s.nextPage}
          data-testid="sahaba-page-next"
          disabled={atEnd}
          onClick={next}
        >
          <Icon name={locale === "ar" ? "chevron" : "chevronForward"} />
        </button>
      </div>
    </div>
  );
}
