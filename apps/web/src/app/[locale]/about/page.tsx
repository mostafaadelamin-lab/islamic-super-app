import type { Metadata } from "next";
import Link from "next/link";
import { isLocale, t } from "@/lib/i18n";
import { href } from "@/lib/locale-path";
import { APP_LINKS } from "@/lib/app-links";
import { ShareAppButton } from "@/components/ShareApp";
import { TourReplayButton } from "@/components/FirstRunTour";
import { Icon } from "@/components/Icon";
import { withBase } from "@/lib/base-path";
import { resolveLocale, type LocaleParams } from "@/lib/page-locale";

export async function generateMetadata({ params }: { params: LocaleParams }): Promise<Metadata> {
  const { locale } = await params;
  return { title: t(isLocale(locale) ? locale : "ar", "about.title") };
}

export default async function AboutPage({ params }: { params: LocaleParams }) {
  const locale = await resolveLocale(params);
  const { playStore, appStore } = APP_LINKS;
  const help = href(locale, "help");
  const suggest = `${help}?title=${encodeURIComponent(t(locale, "about.suggestTitle"))}#contact`;
  return (
    <>
      <h1>{t(locale, "about.title")}</h1>
      <section className="card" aria-labelledby="free-h">
        <h2 id="free-h" style={{ marginTop: 0 }}>
          {t(locale, "about.freeTitle")}
        </h2>
        <p data-testid="free-statement">{t(locale, "about.freeBody")}</p>
        <p>{t(locale, "settings.free")}</p>
        <p>{t(locale, "about.privacy")}</p>
      </section>
      {/* Owner 2026-11-26: the sources and proof page (sources.html) is reachable from «حول التطبيق». */}
      <section className="card" aria-labelledby="proof-h">
        <h2 id="proof-h" style={{ marginTop: 0 }}>
          {t(locale, "about.proofTitle")}
        </h2>
        <p>{t(locale, "about.proofBody")}</p>
        <p>
          <a href={withBase("/sources.html#proof")} data-testid="about-proof-link">
            {t(locale, "about.proofLink")}
          </a>
        </p>
      </section>
      {/* Owner 2026-11-28: the site items left the settings page and live here, next to it in the menu. */}
      <TourReplayButton locale={locale} />
      <section className="card" aria-labelledby="site-h" data-testid="settings-site">
        <h2 id="site-h" style={{ marginTop: 0 }}>
          {t(locale, "about.siteSection")}
        </h2>
        <ul className="settings-links">
          <li>
            <ShareAppButton locale={locale} className="btn-link" />
          </li>
          {playStore ? (
            <li>
              <a href={playStore} data-testid="rate-play">
                <Icon name="star" /> {t(locale, "help.ratePlay")}
              </a>
            </li>
          ) : null}
          {appStore ? (
            <li>
              <a href={appStore} data-testid="rate-appstore">
                <Icon name="star" /> {t(locale, "help.rateAppStore")}
              </a>
            </li>
          ) : null}
          <li>
            <Link href={`${help}#contact`} data-testid="settings-contact">
              <Icon name="mail" /> {t(locale, "help.contact")}
            </Link>
          </li>
          <li>
            <Link href={suggest} data-testid="settings-suggest">
              <Icon name="bulb" /> {t(locale, "about.suggest")}
            </Link>
          </li>
          <li>
            <Link href={help}>
              <Icon name="help" /> {t(locale, "help.faq")}
            </Link>
          </li>
          <li>
            <a href={withBase("/sources.html#proof")} data-testid="settings-proof">
              <Icon name="book" /> {t(locale, "about.proofTitle")}
            </a>
          </li>
          <li>
            <a href={withBase("/privacy-policy.html")} data-testid="settings-privacy">
              <Icon name="shield" /> {t(locale, "about.privacyLink")}
            </a>
          </li>
          <li>
            <Icon name="list" /> {t(locale, "about.ourApps")}{" "}
            <span className="muted small">{t(locale, "about.ourAppsSoon")}</span>
          </li>
        </ul>
      </section>
    </>
  );
}
