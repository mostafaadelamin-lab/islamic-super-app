import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { isLocale } from "@/lib/i18n";
import { ALL_TOPICS, topicById } from "@/lib/rukhas";
import { RukhasTopicView } from "@/components/RukhasView";

export const dynamicParams = false;

type Params = Promise<{ locale: string; topic: string }>;

export function generateStaticParams(): { topic: string }[] {
  return ALL_TOPICS.map((t) => ({ topic: t.id }));
}

export async function generateMetadata({ params }: { params: Params }): Promise<Metadata> {
  const { locale, topic } = await params;
  const tp = topicById(topic);
  if (!tp) return {};
  return { title: locale === "en" ? tp.titleEn : tp.titleAr };
}

/** One topic of «الرُّخَص الشرعية»: its fatwas in full, with the sheikh's recordings. */
export default async function RukhasTopicPage({ params }: { params: Params }) {
  const { locale, topic } = await params;
  const tp = topicById(topic);
  if (!isLocale(locale) || !tp) notFound();
  return <RukhasTopicView locale={locale} topic={tp} />;
}
