import { defaultSession, sessionByPrayer, type Session } from "./adhkar";
import { prayerStore } from "./settings";
import { resolveLocation } from "./cities";
import { todayTimes } from "./next-prayer";

/** صباح from Fajr to Asr, مساء after Asr, by the visitor's own prayer times (the hour rule if they fail). */
export function sessionNow(now: Date = new Date()): Session {
  try {
    const prefs = prayerStore.get();
    const day = todayTimes(now, { ...resolveLocation(prefs), asr: prefs.asr, adjustments: prefs.adjustments });
    return sessionByPrayer(now, day.times.fajr, day.times.asr);
  } catch {
    return defaultSession(now.getHours());
  }
}
