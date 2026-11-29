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
`;
