/**
 * The recitation player docked at the bottom of every page can be slid down to one thin row (owner 2026-11-30:
 * the full player covered the screen while browsing with the audio on). Remembered per browser.
 */
import { createStore } from "./store";

export const playerMinStore = createStore<boolean>("rattil.player.min", false, (raw) => raw === true);
