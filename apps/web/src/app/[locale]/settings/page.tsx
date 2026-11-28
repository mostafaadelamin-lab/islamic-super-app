import type { Metadata } from "next";
import { isLocale, t } from "@/lib/i18n";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";
import { surahAyahs } from "@/lib/server/content";
import { DisplaySettings } from "@/components/DisplaySettings";
import { AccountSync } from "@/components/AccountSync";
import { OfflineStatus } from "@/components/OfflineStatus";
import { AudioSettings } from "@/components/AudioSettings";
import { AudioDownloads } from "@/components/AudioDownloads";
import { SetupSteps } from "@/components/FirstRunTour";

/**
 * The account / bookmark-sync card needs our own sync server, which is not online yet: hidden on the live site
 * (owner 2026-11-18: «هو ايه اللى بيحصل دا», it showed a developer address). Set NEXT_PUBLIC_ACCOUNT_SYNC=1 to show it.
 */
const SHOW_ACCOUNT_SYNC = process.env.NEXT_PUBLIC_ACCOUNT_SYNC === "1";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "settings.title") };
}

/**
 * Settings in the app's order (owner 2026-11-24): display, the permissions the site asks for (location and
 * notifications only), then the reading / audio choices. Owner 2026-11-28: the site items (tour, share, rate,
 * contact, an idea, help, sources, privacy, our apps) moved out of the settings to «حول التطبيق».
 */
export default async function SettingsPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  return (
    <>
      <h1>{t(locale, "settings.title")}</h1>
      <DisplaySettings locale={locale} preview={surahAyahs(1)[1] as string} />
      <section className="card" aria-labelledby="perm-h" data-testid="settings-permissions">
        <h2 id="perm-h" style={{ marginTop: 0 }}>
          {t(locale, "about.permissions")}
        </h2>
        <SetupSteps locale={locale} />
      </section>
      <AudioSettings locale={locale} />
      <AudioDownloads locale={locale} />
      {SHOW_ACCOUNT_SYNC ? <AccountSync locale={locale} /> : null}
      <OfflineStatus locale={locale} />
    </>
  );
}
