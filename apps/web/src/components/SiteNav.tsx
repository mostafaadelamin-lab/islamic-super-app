"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { t, type Locale } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { SITE_GROUPS, groupSegments, isFileItem, itemHref, sectionOf, type SiteGroup } from "@/lib/site-map";
import { Icon } from "./Icon";

function groupActive(pathname: string, locale: Locale, g: SiteGroup): boolean {
  const p = pathname.endsWith("/") ? pathname : `${pathname}/`;
  return groupSegments(g).some((seg) => p.startsWith(href(locale, seg)));
}

/**
 * Website-style header navigation (wide screens): a "Home" link plus one drop-down menu per group of
 * sections. Opens on hover, on keyboard focus and on click; closes on Escape, on leaving and after navigating.
 */
export function SiteNav({ locale }: { locale: Locale }) {
  const pathname = usePathname() ?? "/";
  const [open, setOpen] = useState<number | null>(null);
  // Phones: the same menus inside a side drawer opened from the ☰ button (owner, 2026-11-16).
  const [drawer, setDrawer] = useState(false);
  // A click right after the hover opened a menu must not close it again.
  const hoverAt = useRef(0);
  useEffect(() => {
    setOpen(null);
    setDrawer(false);
  }, [pathname]);
  useEffect(() => {
    document.documentElement.classList.toggle("site-drawer-open", drawer);
    return () => document.documentElement.classList.remove("site-drawer-open");
  }, [drawer]);
  const home = (pathname.endsWith("/") ? pathname : `${pathname}/`) === href(locale);
  return (
    <>
      <button
        type="button"
        className="site-burger"
        aria-expanded={drawer}
        aria-controls="site-nav"
        aria-label={t(locale, drawer ? "common.close" : "nav.menu")}
        data-testid="site-burger"
        onClick={() => setDrawer((d) => !d)}
      >
        {drawer ? <Icon name="close" size={24} /> : <span className="site-burger-lines" aria-hidden="true" />}
      </button>
      {drawer ? (
        <div className="site-drawer-scrim" aria-hidden="true" onClick={() => setDrawer(false)} />
      ) : null}
      <nav
        id="site-nav"
        className={`site-nav${drawer ? " drawer-open" : ""}`}
        aria-label={t(locale, "nav.main")}
        onClick={(e) => {
          // Close the phone drawer as soon as a page link is chosen (also when it is the current page).
          if ((e.target as HTMLElement).closest("a")) {
            setDrawer(false);
            setOpen(null);
          }
        }}
        onKeyDown={(e) => {
          if (e.key !== "Escape") return;
          setOpen(null);
          setDrawer(false);
        }}
      >
        <ul className="site-nav-list">
          <li>
            <Link className="site-nav-top" href={href(locale)} aria-current={home ? "page" : undefined}>
              {t(locale, "nav.home")}
            </Link>
          </li>
          {SITE_GROUPS.map((g, i) => {
            const active = groupActive(pathname, locale, g);
            const isOpen = open === i;
            const panelId = `site-menu-${i}`;
            return (
              <li
                key={g.title}
                className={`site-nav-group${isOpen ? " open" : ""}`}
                onMouseEnter={() => {
                  hoverAt.current = Date.now();
                  setOpen(i);
                }}
                onMouseLeave={() => setOpen((o) => (o === i ? null : o))}
              >
                <button
                  type="button"
                  className="site-nav-top"
                  aria-expanded={isOpen}
                  aria-controls={panelId}
                  data-active={active || undefined}
                  onClick={() => setOpen(isOpen && Date.now() - hoverAt.current > 400 ? null : i)}
                >
                  {t(locale, g.title)}
                  <span className="site-nav-caret" aria-hidden="true" />
                </button>
                <div className="site-menu" id={panelId} hidden={!isOpen}>
                  <div className="site-menu-head">
                    <span className="site-menu-icon">
                      <Icon name={g.icon} size={26} />
                    </span>
                    <span>
                      <strong>{t(locale, g.title)}</strong>
                      <span className="muted small">{t(locale, g.sub)}</span>
                    </span>
                  </div>
                  <ul className="site-menu-list">
                    {g.items.map((p) => {
                      const s = sectionOf(p);
                      const body = (
                        <>
                          <span className="site-menu-item-icon">
                            <Icon name={s.icon} size={20} />
                          </span>
                          <span>
                            <strong>{t(locale, s.title)}</strong>
                            <span className="muted small">{t(locale, s.sub)}</span>
                          </span>
                        </>
                      );
                      return (
                        <li key={p}>
                          {isFileItem(p) ? (
                            <a href={itemHref(locale, p)} onFocus={() => setOpen(i)} data-menu-item={p}>
                              {body}
                            </a>
                          ) : (
                            <Link href={itemHref(locale, p)} onFocus={() => setOpen(i)} data-menu-item={p}>
                              {body}
                            </Link>
                          )}
                        </li>
                      );
                    })}
                  </ul>
                </div>
              </li>
            );
          })}
        </ul>
      </nav>
    </>
  );
}
