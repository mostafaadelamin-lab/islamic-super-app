/**
 * Styles of «الصحابة والقصص» (owner 2026-11-29), rendered with its components instead of globals.css, so a
 * change here only touches the pages that show them (owner rule: upload changed files only).
 */
export const SAHABA_CSS = `
.sh-entry, .sh-day {
  display: flex;
  gap: var(--space-md);
  align-items: center;
  padding: var(--space-md) var(--space-lg);
  border-radius: var(--radius-lg);
  color: #f3e9d2;
  text-decoration: none;
  margin: var(--space-sm) 0 var(--space-md);
}
.sh-entry { background: linear-gradient(180deg, #8a5a2b, #5e3a1a); }
.sh-entry strong, .sh-day strong { color: #f3e9d2; font-size: 1.15em; }
.sh-entry .sh-sub, .sh-day .sh-sub { color: rgba(243, 233, 210, 0.85); font-size: var(--font-size-sm); }
.sh-new { background: #d9b25e; color: #3b2410; border-radius: 999px; padding: 0 8px; font-size: 0.75em; margin-inline-start: 6px; }
.sh-day { display: block; background: linear-gradient(135deg, #8a5a2b, #5e3a1a); }
.sh-day .sh-kicker { color: #d9b25e; font-size: var(--font-size-sm); }
.sh-day h3 { margin: 2px 0; color: #f3e9d2; }
.sh-pills { display: flex; gap: 6px; flex-wrap: wrap; margin-top: var(--space-sm); }
.sh-pill {
  display: inline-flex; gap: 4px; align-items: center;
  background: rgba(243, 233, 210, 0.16); color: #f3e9d2;
  border: 0; border-radius: 999px; padding: 4px 12px; font: inherit; font-size: var(--font-size-sm);
  cursor: pointer; text-decoration: none;
}
.sh-doors { display: grid; gap: var(--space-sm); grid-template-columns: repeat(auto-fill, minmax(min(100%, 150px), 1fr)); }
.sh-door {
  display: flex; flex-direction: column; align-items: center; gap: 6px; text-align: center;
  padding: var(--space-md); border-radius: var(--radius-md); background: var(--color-surface);
  border: 1px solid var(--color-line); color: var(--color-ink); cursor: pointer; font: inherit;
}
.sh-door-wide { flex-direction: row; text-align: start; grid-column: 1 / -1; }
.sh-door .sh-ico { background: var(--color-accent-soft); color: var(--color-primary); border-radius: var(--radius-md); padding: 8px; display: inline-flex; }
.sh-door strong { font-size: 1.02em; }
.sh-marks { display: flex; gap: 4px; flex-wrap: wrap; align-items: center; }
.sh-b { display: inline-flex; gap: 3px; align-items: center; border-radius: 999px; padding: 0 7px; font-size: 11px; line-height: 1.7; }
.sh-b-read { background: #f1e2c4; color: #7a5520; }
.sh-b-audio { background: #dde8ee; color: #2d5670; }
.sh-b-done { background: #dcebdd; color: #2e6b3a; }
.sh-list { list-style: none; padding: 0; margin: 0; display: grid; gap: 6px; }
.sh-item {
  display: flex; gap: var(--space-sm); align-items: center; width: 100%; text-align: start;
  padding: var(--space-sm) var(--space-md); border-radius: var(--radius-md); background: var(--color-surface);
  border: 1px solid var(--color-line); color: var(--color-ink); font: inherit; cursor: pointer;
}
.sh-item .sh-num { flex: 0 0 34px; height: 34px; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; background: var(--color-accent-soft); color: var(--color-primary); }
.sh-item .sh-num.sh-done { background: #dcebdd; color: #2e6b3a; }
.sh-item .tile-text { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.sh-hadith-ten { background: var(--color-surface); border: 1px solid var(--color-line); border-radius: var(--radius-md); padding: var(--space-md); line-height: 2; }
.sh-listen { background: #3b2410; color: #f3e9d2; border-radius: var(--radius-lg); padding: var(--space-sm) var(--space-md); margin-bottom: var(--space-sm); }
.sh-listen-row { display: flex; gap: var(--space-sm); align-items: center; }
.sh-listen-row button.sh-play { background: #d9b25e; color: #3b2410; border: 0; border-radius: 50%; width: 42px; height: 42px; display: inline-flex; align-items: center; justify-content: center; cursor: pointer; flex: 0 0 42px; }
.sh-listen-row .muted { color: rgba(243, 233, 210, 0.8); }
.sh-tabs { display: flex; gap: 6px; margin: var(--space-sm) 0; }
.sh-read { background: var(--color-surface); border: 1px solid var(--color-line); border-radius: var(--radius-lg); padding: var(--space-lg); }
.sh-read h2 { text-align: center; color: var(--color-primary); margin-top: 0; }
.sh-read p { line-height: 2.1; margin: 0 0 var(--space-sm); }
.sh-read p.sh-head { font-weight: 700; color: var(--color-primary); }
.sh-read p.sh-quote { text-align: center; color: var(--color-primary); }
.sh-read .sh-stars { text-align: center; color: #d9b25e; letter-spacing: 1em; }
.sh-word { text-decoration: underline dotted #b8862f; text-decoration-thickness: 2px; text-underline-offset: 5px; cursor: pointer; background: none; border: 0; padding: 0; font: inherit; color: inherit; }
.sh-meaning { position: sticky; bottom: var(--space-sm); background: var(--color-accent-soft); border: 1px solid var(--color-line); border-radius: var(--radius-md); padding: var(--space-sm) var(--space-md); margin-top: var(--space-sm); }
.sh-source { display: flex; gap: var(--space-sm); align-items: center; border-top: 1px solid var(--color-line); margin-top: var(--space-md); padding-top: var(--space-sm); font-size: var(--font-size-sm); color: var(--color-muted); }
.sh-source span { flex: 1; }
.sh-hadith { background: var(--color-accent-soft); border-radius: var(--radius-md); padding: var(--space-md); line-height: 2.1; }
.sh-quiz-opt { display: flex; width: 100%; text-align: start; padding: var(--space-sm) var(--space-md); margin-bottom: 6px; border-radius: var(--radius-md); border: 1px solid var(--color-line); background: var(--color-surface); color: var(--color-ink); font: inherit; cursor: pointer; }
.sh-quiz-opt.sh-right { border: 2px solid #2e6b3a; background: rgba(46, 107, 58, 0.08); }
.sh-quiz-opt.sh-wrong { border: 2px solid #9a3b2b; }
.sh-proof { background: var(--color-accent-soft); border-radius: var(--radius-md); padding: var(--space-sm) var(--space-md); line-height: 1.9; }
.sh-star { color: #d9b25e; font-size: 1.6em; }
.sh-star.sh-off { color: var(--color-line); }
.sh-mt { margin-top: var(--space-sm); }
.sh-gap { gap: 6px; align-items: center; }
.sh-cards { display: grid; gap: var(--space-sm); grid-template-columns: repeat(auto-fill, minmax(min(100%, 170px), 1fr)); }
.sh-card { border-radius: var(--radius-lg); padding: var(--space-md); text-align: center; min-height: 220px; display: flex; flex-direction: column; gap: 4px; }
.sh-card-won { background: linear-gradient(180deg, #8a5a2b, #4e2f14); border: 2px solid #d9b25e; color: #f3e9d2; }
.sh-card-won small { color: #d9b25e; }
.sh-card-won p { color: rgba(243, 233, 210, 0.85); font-size: 12px; line-height: 1.6; margin-top: auto; }
.sh-card-locked { background: var(--color-surface-2); color: var(--color-muted); justify-content: center; }
@media (prefers-color-scheme: dark) {
  .sh-b-read { background: #4a3a22; color: #e9cf9a; }
  .sh-b-audio { background: #243a4a; color: #a9c8da; }
  .sh-b-done, .sh-item .sh-num.sh-done { background: #22422e; color: #a8d5b0; }
}
/* ——— Books (owner 2026-11-30: «اكنه كتاب») ——— */
@font-face { font-family: "Amiri"; src: url("/fonts/Amiri-Regular.woff2") format("woff2"); font-display: swap; }
@font-face { font-family: "Amiri"; font-weight: 700; src: url("/fonts/Amiri-Bold.woff2") format("woff2"); font-display: swap; }
:root { --sh-paper: #fbf5e6; --sh-paper-edge: #ead9b5; --sh-ink: #3b2410; --sh-gold: #b8862f; --sh-title: #5e3a1a; --sh-muted: #7a5a36; --sh-line: #d9c39a; }
@media (prefers-color-scheme: dark) {
  :root { --sh-paper: #2a2118; --sh-paper-edge: #1e1711; --sh-ink: #efe3c8; --sh-gold: #d9b25e; --sh-title: #e9cf9a; --sh-muted: #b8a27e; --sh-line: #5a4630; }
}
.sh-bookface { font-family: "Amiri", serif; }
.sh-green { color: #2e6b3a; }
.sh-center { text-align: center; justify-content: center; }
.sh-gold-btn { background: #d9b25e; color: #3b2410; border: 0; font-weight: 600; }
.sh-day h3 { font-family: "Amiri", serif; font-size: 1.6em; }
.sh-cover {
  position: relative; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center;
  aspect-ratio: 0.74; border-radius: 3px 7px 7px 3px; color: #f3e9d2; padding: 14px 12px; box-shadow: 0 6px 10px rgba(59, 36, 16, 0.33);
}
[dir="rtl"] .sh-cover { border-radius: 7px 3px 3px 7px; }
.sh-cover-frame { position: absolute; inset: 6px 8px; border: 1px solid rgba(217, 178, 94, 0.6); border-radius: 3px; }
.sh-cover-star { color: #d9b25e; font-size: 12px; }
.sh-cover strong { font-family: "Amiri", serif; font-size: 1.08em; line-height: 1.35; color: #f3e9d2; }
.sh-cover small { position: absolute; bottom: 10px; left: 0; right: 0; font-size: 10.5px; color: rgba(243, 233, 210, 0.8); }
.sh-lib-head { display: flex; align-items: baseline; justify-content: space-between; margin-top: var(--space-md); }
.sh-shelf { display: grid; grid-template-columns: repeat(3, 1fr); column-gap: 10px; row-gap: 0; }
.sh-shelf > :last-child:nth-child(3n + 1) { grid-column: 2; }
@media (min-width: 760px) {
  .sh-shelf { grid-template-columns: repeat(7, 1fr); column-gap: 16px; }
  .sh-shelf > :last-child:nth-child(3n + 1) { grid-column: auto; }
  .sh-cover strong { font-size: 1.2em; }
}
.sh-book-btn {
  display: flex; flex-direction: column; gap: 4px; background: none; border: 0; padding: 10px 0 18px; font: inherit; color: inherit; cursor: pointer; text-align: start;
  background-image: linear-gradient(#a8743d, #6b4320); background-size: calc(100% + 10px) 10px; background-position: bottom center; background-repeat: no-repeat;
}
.sh-book-meta { font-size: 11px; color: var(--sh-muted); margin-top: 4px; }
.sh-book-read { font-size: 11px; color: #2e6b3a; }
.sh-progress { height: 4px; border-radius: 4px; background: var(--sh-line); overflow: hidden; }
.sh-progress i { display: block; height: 100%; background: #2e6b3a; }
.sh-continue {
  display: flex; gap: var(--space-sm); align-items: center; width: 100%; text-align: start; font: inherit; color: var(--sh-ink); cursor: pointer;
  background: var(--sh-paper); border: 1px solid var(--sh-line); border-radius: var(--radius-md); padding: var(--space-sm) var(--space-md); margin-top: var(--space-sm);
}
.sh-continue .tile-text { flex: 1; display: flex; flex-direction: column; }
.sh-continue strong { font-size: 1.1em; }
.sh-mini { flex: 0 0 26px; height: 36px; border-radius: 3px; }
.sh-book-head { display: flex; gap: var(--space-md); align-items: center; margin: var(--space-md) 0; }
.sh-book-head-cover { flex: 0 0 104px; display: block; }
.sh-book-head h2 { margin: 0; color: var(--sh-title); }
.sh-book-head p { margin: 2px 0; }
.sh-toc-paper {
  background: radial-gradient(ellipse at 50% 30%, var(--sh-paper) 0, var(--sh-paper-edge) 100%);
  border: 1.6px solid var(--sh-gold); border-radius: 6px; padding: var(--space-md); margin-top: var(--space-md); color: var(--sh-ink);
}
.sh-band { display: flex; align-items: center; gap: 8px; font-family: "Amiri", serif; font-weight: 700; font-size: 1.35em; color: var(--sh-title); }
.sh-band::before, .sh-band::after { content: ""; flex: 1; height: 10px; background: radial-gradient(circle, var(--sh-gold) 2px, transparent 3px) 0 50% / 12px 10px repeat-x; }
.sh-toc { list-style: none; margin: 0; padding: 0; }
.sh-toc button {
  display: flex; align-items: center; gap: 6px; width: 100%; background: none; border: 0; border-bottom: 1px solid color-mix(in srgb, var(--sh-line) 55%, transparent);
  padding: 7px 0; font: inherit; color: inherit; cursor: pointer; text-align: start;
}
.sh-toc-n { flex: 0 0 28px; font-family: "Amiri", serif; font-weight: 700; color: var(--sh-gold); }
.sh-toc-t { display: flex; flex-direction: column; line-height: 1.35; min-width: 0; }
.sh-toc-t .sh-bookface { font-size: 1.12em; }
.sh-toc-t small { color: var(--sh-muted); font-size: 11.5px; }
.sh-toc-dots { flex: 1 1 24px; min-width: 16px; border-bottom: 2px dotted var(--sh-line); transform: translateY(4px); }
.sh-toc-pg { font-family: "Amiri", serif; }
.sh-toc-done { flex: 0 0 18px; color: #2e6b3a; display: inline-flex; }
.sh-reader { margin-top: var(--space-sm); }
.sh-paper {
  position: relative; height: clamp(380px, calc(100dvh - 170px), 820px); overflow: hidden; touch-action: pan-y;
  background: radial-gradient(ellipse at 50% 40%, var(--sh-paper) 0, var(--sh-paper-edge) 100%); border-radius: 6px 6px 0 0;
  box-shadow: inset 0 0 0 10px transparent, 0 8px 24px rgba(59, 36, 16, 0.18);
}
.sh-paper::before {
  content: ""; position: absolute; inset: 10px; border: 1.6px solid var(--sh-gold); border-radius: 6px; pointer-events: none;
  box-shadow: inset 0 0 0 3.5px var(--sh-paper), inset 0 0 0 4.5px color-mix(in srgb, var(--sh-gold) 55%, transparent); z-index: 1;
}
.sh-flow {
  position: absolute; inset: 30px 32px 24px; columns: 1; column-gap: 64px; column-fill: auto; overflow: hidden;
  font-family: "Amiri", serif; font-size: 1.22rem; line-height: 2; color: var(--sh-ink);
}
@media (min-width: 900px) {
  .sh-flow { columns: 2; column-gap: 80px; inset: 34px 44px 26px; }
  .sh-paper::after { content: ""; position: absolute; top: 10px; bottom: 10px; left: 50%; width: 40px; transform: translateX(-50%); background: linear-gradient(90deg, transparent, rgba(122, 74, 28, 0.16), transparent); pointer-events: none; }
}
.sh-pages h2 { font-family: "Amiri", serif; text-align: center; color: var(--sh-title); margin: 0; font-size: 1.45em; line-height: 1.5; }
.sh-pages .sh-subtitle { text-align: center; color: var(--sh-gold); margin: 0 0 6px; font-size: 0.85em; }
.sh-pages p { margin: 0 0 6px; text-align: justify; orphans: 2; widows: 2; }
.sh-pages p.sh-head { color: var(--sh-title); font-weight: 700; text-align: start; }
.sh-pages p.sh-quote { text-align: center; color: var(--sh-title); }
.sh-pages .sh-stars { text-align: center; color: var(--sh-gold); }
.sh-pages .sh-hadith { background: color-mix(in srgb, var(--sh-gold) 10%, transparent); color: var(--sh-title); border-radius: 0; padding: 0 4px; }
.sh-pages h3 { font-family: "Amiri", serif; color: var(--sh-title); margin: 6px 0; }
.sh-endpage { position: absolute; inset: 16px; padding: 8px 12px; overflow: auto; z-index: 2; color: var(--sh-ink); background: radial-gradient(ellipse at 50% 40%, var(--sh-paper) 0, var(--sh-paper-edge) 100%); }
.sh-end { max-width: 560px; margin: var(--space-lg) auto 0; display: flex; flex-direction: column; gap: var(--space-sm); }
.sh-pagebar {
  display: flex; align-items: center; gap: var(--space-sm); padding: 6px 12px; background: var(--sh-paper-edge); color: var(--sh-muted);
  border-radius: 0 0 6px 6px; font-size: var(--font-size-sm);
}
.sh-pagebar-src { flex: 1; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
.sh-pagebar .sh-bookface { color: var(--sh-title); font-size: 1.1em; }
.sh-turn { background: var(--sh-paper); border: 1px solid var(--sh-line); border-radius: 50%; width: 34px; height: 34px; display: inline-flex; align-items: center; justify-content: center; color: var(--sh-title); cursor: pointer; }
.sh-turn:disabled { opacity: 0.35; cursor: default; }
.sh-meaning { position: fixed; left: 50%; transform: translateX(-50%); bottom: 16px; width: min(560px, calc(100% - 32px)); z-index: 60; box-shadow: 0 -6px 24px rgba(0, 0, 0, 0.2); border-top: 3px solid var(--sh-gold); background: var(--sh-paper); color: var(--sh-ink); }
.sh-meaning-x { float: inline-end; background: none; border: 0; font-size: 1.4em; line-height: 1; cursor: pointer; color: inherit; }
.sh-mini-cover { flex: 0 0 22px; height: 30px; border-radius: 3px; background: linear-gradient(90deg, #341e0a, #5e3a1a); }
`;
