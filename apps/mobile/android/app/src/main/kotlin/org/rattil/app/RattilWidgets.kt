package org.rattil.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Typeface
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/*
 * The seven home-screen widgets added 2026-11-29 (owner approved the mockups in project-files
 * _sync/new-widgets): Hijri date, ayah, dhikr, Mushaf + khatma, Ramadan and the Eids, the dhikr of the
 * time, and all the times (large). Our own design in the user's colour style ("pal"), next to the two
 * prayer widgets. Data: "rattil.widget", written by lib/data/home_widget_sync.dart. A tap opens the
 * matching page (rattil://widget?homeWidget&to=..., read by lib/data/shortcuts.dart widgetRequest).
 */

/** Shared drawing for the seven widgets: size, colours, texts and the tap. */
abstract class RattilWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val json = widgetData.getString("rattil.widget", null)
        val root = try {
            if (json == null) null else JSONObject(json)
        } catch (e: Exception) {
            null
        }
        val now = System.currentTimeMillis()
        for (id in appWidgetIds) {
            val size = WidgetSize.of(appWidgetManager.getAppWidgetOptions(id))
            val pal = WidgetStyle.palette(json)
            val views = try {
                if (root == null) empty(context) else draw(context, Ctx(root, now, pal, size))
            } catch (e: Exception) {
                empty(context)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        // The user resized it: small and wide layouts differ.
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context))
    }

    /** The widget for the data in [c]. */
    abstract fun draw(context: Context, c: Ctx): RemoteViews

    private fun empty(context: Context): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.widget_message)
        v.setTextViewText(R.id.message, "رتّل وصلِّ\nافتح التطبيق · Open the app")
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "home"))
        return v
    }

    /** Everything a widget draws from. */
    class Ctx(val root: JSONObject, val now: Long, val pal: String, val size: WidgetSize) {
        val ar = root.optString("lang", "ar") != "en"
        val c12 = root.optBoolean("c12", true)
        val gold = WidgetStyle.gold(pal)
        val muted = WidgetStyle.muted(pal)
        fun d(s: String) = WidgetStyle.digits(s, ar)
        fun t(arabic: String, english: String) = if (ar) arabic else english
        /** Today's entry of "days" (local date), or null. */
        fun today(): JSONObject? = dayAt(now)
        fun dayAt(ms: Long): JSONObject? {
            val key = iso(ms)
            val days = root.optJSONArray("days") ?: return null
            for (i in 0 until days.length()) if (days.getJSONObject(i).optString("d") == key) return days.getJSONObject(i)
            return null
        }
        fun clock(ms: Long) = WidgetStyle.clock(ms, c12, ar)
        fun frame(v: RemoteViews) = v.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyle.frame(pal))
    }

    companion object {
        fun iso(ms: Long): String {
            val cal = Calendar.getInstance().apply { timeInMillis = ms }
            return String.format(
                Locale.US, "%04d-%02d-%02d",
                cal.get(Calendar.YEAR), cal.get(Calendar.MONTH) + 1, cal.get(Calendar.DAY_OF_MONTH),
            )
        }

        /** Opens the app at [to] (see widgetRequest in lib/data/shortcuts.dart). */
        fun open(context: Context, to: String, args: String = "") =
            HomeWidgetLaunchIntent.getActivity(
                context, MainActivity::class.java, Uri.parse("rattil://widget?homeWidget=1&to=$to$args"),
            )

        /** Hour count since 1970 (local), so the ayah and the dhikr turn every hour. */
        fun hourIndex(now: Long): Long {
            val off = Calendar.getInstance().apply { timeInMillis = now }.let {
                it.get(Calendar.ZONE_OFFSET) + it.get(Calendar.DST_OFFSET)
            }
            return (now + off) / 3_600_000L
        }

        /** Prayer key → time (ms) for [day] (fajr, sunrise, dhuhr, asr, maghrib, isha). */
        fun times(day: JSONObject?): Map<String, Long> {
            val out = LinkedHashMap<String, Long>()
            if (day == null) return out
            val p = day.getJSONArray("p")
            for (j in 0 until p.length()) {
                val e = p.getJSONArray(j)
                out[e.getString(0)] = e.getLong(2)
                if (j == 0 && day.has("sr")) out["sunrise"] = day.getLong("sr")
            }
            return out
        }

        /** "مرة" / "مرتان" / "مرات" after a count. */
        fun times(n: Int, ar: Boolean): String = if (!ar) (if (n == 1) "time" else "times") else when {
            n == 1 -> "مرة"
            n == 2 -> "مرتان"
            n in 3..10 -> "مرات"
            else -> "مرة"
        }
    }
}

/** The widget's size in dp (portrait: the narrowest width and the tallest height). */
data class WidgetSize(val widthDp: Int, val heightDp: Int) {
    /** Wide (4 cells) rather than square (2 cells). */
    val wide get() = widthDp >= 200

    companion object {
        fun of(o: Bundle?): WidgetSize = WidgetSize(
            o?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)?.takeIf { it > 0 } ?: 110,
            o?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)?.takeIf { it > 0 } ?: 110,
        )
    }
}

/** 1. The Hijri date: month, day, year with the Gregorian date, weekday. */
class HijriDateWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.widget_hijri)
        c.frame(v)
        val day = c.today() ?: return v.also { it.setTextViewText(R.id.hijri_month, c.t("افتح التطبيق", "Open the app")) }
        val loc = if (c.ar) Locale("ar") else Locale.ENGLISH
        val cal = Calendar.getInstance().apply { timeInMillis = c.now }
        v.setTextColor(R.id.hijri_month, c.gold)
        v.setTextViewText(R.id.hijri_month, day.optString("hm"))
        v.setTextViewText(R.id.hijri_day, c.d(day.optInt("hn").toString()))
        val greg = SimpleDateFormat("d MMMM", loc).format(cal.time)
        v.setTextViewText(R.id.hijri_year, c.d("${day.optInt("hy")} ${c.t("هـ", "AH")} · $greg"))
        v.setTextColor(R.id.hijri_year, c.muted)
        v.setTextViewText(R.id.hijri_weekday, SimpleDateFormat("EEEE", loc).format(cal.time))
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "prayer"))
        return v
    }
}

/** 2. An ayah from the KFGQPC text in the Mushaf font, one an hour; a tap opens it in the Mushaf. */
class AyahWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.widget_ayah)
        c.frame(v)
        val list = c.root.optJSONArray(if (c.size.wide) "aym" else "ays")
            ?.takeIf { it.length() > 0 } ?: c.root.optJSONArray("ays") ?: return v
        val e = list.getJSONArray((hourIndex(c.now) % list.length()).toInt())
        val text = e.getString(0)
        val dm = context.resources.displayMetrics
        val pad = if (c.size.wide) 44 else 30
        val w = ((c.size.widthDp - pad) * dm.density).toInt().coerceAtLeast(80)
        val h = ((c.size.heightDp - 52) * dm.density).toInt().coerceAtLeast(60)
        v.setImageViewBitmap(R.id.ayah_text, AyahText.render(context, text, w, h, if (c.size.wide) 22f else 21f, dm.scaledDensity))
        v.setTextViewText(R.id.ayah_ref, c.d("${e.getString(1)} · ${e.getInt(2)}"))
        v.setTextColor(R.id.ayah_ref, c.gold)
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "ayah", "&s=${e.getInt(3)}&a=${e.getInt(2)}"))
        return v
    }
}

/** Draws Quran text in the bundled KFGQPC Uthmanic font (launchers cannot use an app font in a TextView). */
object AyahText {
    private var font: Typeface? = null
    private const val FONT = "flutter_assets/assets/fonts/KFGQPC-HAFS-Uthmanic-v22.ttf"

    private fun typeface(context: Context): Typeface = font ?: try {
        Typeface.createFromAsset(context.assets, FONT)
    } catch (e: Exception) {
        Typeface.SERIF
    }.also { font = it }

    /** [text] centred in [w]×[h] px, from [sp] down until it fits. */
    fun render(context: Context, text: String, w: Int, h: Int, sp: Float, scaled: Float): Bitmap {
        val paint = TextPaint(TextPaint.ANTI_ALIAS_FLAG).apply {
            typeface = typeface(context)
            color = Color.parseColor("#F3E9D2")
        }
        var size = sp
        var layout: StaticLayout
        while (true) {
            paint.textSize = size * scaled
            layout = StaticLayout.Builder.obtain(text, 0, text.length, paint, w)
                .setAlignment(Layout.Alignment.ALIGN_CENTER)
                .setLineSpacing(0f, 1.05f)
                .setIncludePad(true)
                .build()
            if (layout.height <= h || size <= 11f) break
            size -= 1f
        }
        val bh = layout.height.coerceAtMost(h).coerceAtLeast(1)
        val bmp = Bitmap.createBitmap(w, bh, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        layout.draw(canvas)
        return bmp
    }
}

/** 3. A dhikr from the app's adhkar (the ones of the dhikr reminders), one an hour; a tap opens the tasbih. */
class DhikrWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val all = c.root.optJSONArray("dk") ?: JSONArray()
        val list = if (c.size.wide) (0 until all.length()).toList()
        else (0 until all.length()).filter { all.getJSONArray(it).getString(0).length <= 40 }
        val v = RemoteViews(context.packageName, if (c.size.wide) R.layout.widget_dhikr_wide else R.layout.widget_dhikr_small)
        c.frame(v)
        if (list.isEmpty()) return v
        val e = all.getJSONArray(list[(hourIndex(c.now) % list.size).toInt()])
        v.setTextViewText(R.id.dhikr_text, e.getString(0))
        if (c.size.wide) {
            val n = e.getInt(1)
            v.setTextViewText(R.id.dhikr_count, c.d(n.toString()))
            v.setTextColor(R.id.dhikr_count, c.gold)
            v.setTextViewText(R.id.dhikr_times, times(n, c.ar))
            v.setTextColor(R.id.dhikr_times, c.muted)
        } else {
            v.setTextViewText(R.id.dhikr_label, c.t("ذِكر", "Dhikr"))
            v.setTextColor(R.id.dhikr_label, c.gold)
            v.setTextViewText(R.id.dhikr_hint, c.t("اضغط للتسبيح", "Tap to count"))
            v.setTextColor(R.id.dhikr_hint, c.muted)
        }
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "tasbih"))
        return v
    }
}

/** 4. The Mushaf: the last page read and the khatma plan's progress. */
class MushafWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val wide = c.size.wide
        val v = RemoteViews(context.packageName, if (wide) R.layout.widget_mushaf_wide else R.layout.widget_mushaf_small)
        c.frame(v)
        val mu = c.root.optJSONObject("mu")
        val kh = c.root.optJSONObject("kh")
        val surah = mu?.optString("sn") ?: c.t("الفاتحة", "Al-Fatihah")
        val page = mu?.optInt("pg") ?: 1
        val juz = mu?.optInt("j") ?: 1
        v.setTextViewText(R.id.mushaf_label, if (mu == null) c.t("ابدأ القراءة", "Start reading") else c.t("آخر صفحة", "Last page"))
        v.setTextColor(R.id.mushaf_label, c.muted)
        v.setTextViewText(R.id.mushaf_surah, surah)
        v.setTextColor(R.id.khatma_title, c.gold)
        v.setTextViewText(R.id.khatma_title, c.t("الختمة", "Khatma"))
        val ayahTap = open(context, "mushaf", "&s=${mu?.optInt("s") ?: 1}&a=${mu?.optInt("a") ?: 1}")
        if (wide) {
            v.setTextViewText(R.id.mushaf_page, c.d(c.t("صفحة $page · الجزء $juz", "Page $page · Juz $juz")))
            v.setTextColor(R.id.mushaf_page, c.gold)
            if (kh != null) {
                v.setTextViewText(R.id.khatma_day, c.d(c.t("اليوم ${kh.optInt("day")}", "Day ${kh.optInt("day")}")))
                v.setTextViewText(
                    R.id.khatma_wird,
                    c.d(c.t("ورد اليوم: صفحة ${kh.optInt("f")} إلى ${kh.optInt("t")}", "Today: pages ${kh.optInt("f")}–${kh.optInt("t")}")),
                )
                v.setTextViewText(R.id.khatma_done, c.d(c.t("${kh.optInt("d")} من ${kh.optInt("w")} يوم", "${kh.optInt("d")} of ${kh.optInt("w")} days")))
                v.setTextViewText(R.id.khatma_pct, c.d("${kh.optInt("pct")}٪".let { if (c.ar) it else it.replace("٪", "%") }))
                v.setProgressBar(R.id.khatma_bar, 100, kh.optInt("pct"), false)
                v.setViewVisibility(R.id.khatma_bar, View.VISIBLE)
            } else {
                v.setTextViewText(R.id.khatma_day, "")
                v.setTextViewText(R.id.khatma_wird, c.t("ابدأ خطة ختمة", "Start a khatma plan"))
                v.setTextViewText(R.id.khatma_done, "")
                v.setTextViewText(R.id.khatma_pct, "")
                v.setViewVisibility(R.id.khatma_bar, View.INVISIBLE)
            }
            v.setTextColor(R.id.khatma_done, c.muted)
            v.setTextColor(R.id.khatma_pct, c.muted)
            v.setOnClickPendingIntent(R.id.mushaf_panel, ayahTap)
            v.setOnClickPendingIntent(R.id.khatma_panel, open(context, "khatma"))
        } else {
            v.setTextViewText(R.id.mushaf_page, c.d(c.t("صفحة $page", "Page $page")))
            v.setTextColor(R.id.mushaf_page, c.muted)
            if (kh != null) {
                v.setTextViewText(R.id.khatma_done, c.d("${kh.optInt("d")} / ${kh.optInt("w")}"))
                v.setTextColor(R.id.khatma_done, c.gold)
                v.setProgressBar(R.id.khatma_bar, 100, kh.optInt("pct"), false)
                v.setViewVisibility(R.id.khatma_row, View.VISIBLE)
            } else {
                v.setViewVisibility(R.id.khatma_row, View.GONE)
            }
            v.setOnClickPendingIntent(R.id.widget_root, ayahTap)
        }
        return v
    }
}

/** 5. Days left to Ramadan, Eid al-Fitr and Eid al-Adha (Umm al-Qura with the user's shift). */
class SeasonsWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val v = RemoteViews(context.packageName, if (c.size.wide) R.layout.widget_seasons_wide else R.layout.widget_seasons_small)
        c.frame(v)
        val ss = c.root.optJSONArray("ss") ?: JSONArray()
        val names = intArrayOf(R.id.season_name_0, R.id.season_name_1, R.id.season_name_2)
        val nums = intArrayOf(R.id.season_days_0, R.id.season_days_1, R.id.season_days_2)
        val units = intArrayOf(R.id.season_unit_0, R.id.season_unit_1, R.id.season_unit_2)
        val today = Calendar.getInstance().apply { timeInMillis = c.now }.let { day(it) }
        val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
        for (i in 0 until minOf(3, ss.length())) {
            val e = ss.getJSONArray(i)
            v.setTextViewText(names[i], e.getString(1))
            var left: Long? = null
            for (j in 2 until e.length()) {
                val d = fmt.parse(e.getString(j)) ?: continue
                val n = (day(Calendar.getInstance().apply { time = d }) - today)
                if (n >= 0) {
                    left = n
                    break
                }
            }
            v.setTextViewText(nums[i], if (left == null) "—" else if (left == 0L) c.t("اليوم", "Today") else c.d(left.toString()))
            v.setTextColor(nums[i], c.gold)
            if (c.size.wide) {
                v.setTextViewText(units[i], if (left == 0L) "" else c.t("يوم", "days"))
                v.setTextColor(units[i], c.muted)
            }
        }
        if (!c.size.wide) {
            v.setTextViewText(R.id.season_note, c.t("يوم متبقي (تقريبي)", "days left (approx.)"))
            v.setTextColor(R.id.season_note, c.muted)
        }
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "home"))
        return v
    }

    /** Whole days since 1970 for the local calendar day of [cal]. */
    private fun day(cal: Calendar): Long =
        java.util.GregorianCalendar(java.util.TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(cal.get(Calendar.YEAR), cal.get(Calendar.MONTH), cal.get(Calendar.DAY_OF_MONTH))
        }.timeInMillis / 86_400_000L
}

/** The adhkar of this part of the day and the next one (shared with the iPhone widget's rules). */
object TimeDhikr {
    /** Duha starts a quarter of an hour after sunrise. */
    const val DUHA_AFTER_SUNRISE = 15 * 60_000L

    /** (now title, now tap, next title, next time ms or null for "after <prayer>"). */
    data class Part(val now: String, val to: String, val next: String, val nextAt: Long?)

    fun at(c: RattilWidget.Ctx): Part? {
        val today = RattilWidget.times(c.today())
        if (today.isEmpty()) return null
        val tomorrow = RattilWidget.times(c.dayAt(c.now + 86_400_000L))
        val fajr = today["fajr"] ?: return null
        val sunrise = today["sunrise"] ?: return null
        val dhuhr = today["dhuhr"] ?: return null
        val asr = today["asr"] ?: return null
        val isha = today["isha"] ?: return null
        val duha = sunrise + DUHA_AFTER_SUNRISE
        val morning = c.t("أذكار الصباح", "Morning adhkar")
        val evening = c.t("أذكار المساء", "Evening adhkar")
        val sleep = c.t("أذكار النوم", "Sleep adhkar")
        val prayerAdhkar = c.t("أذكار بعد الصلاة", "After-prayer adhkar")
        val duhaName = c.t("صلاة الضحى", "Duha prayer")
        val t = c.now
        return when {
            t < fajr -> Part(sleep, "hisn&id=sleep", morning, fajr)
            t < duha -> Part(morning, "adhkar&session=morning", duhaName, duha)
            t < dhuhr -> Part(duhaName, "adhkar&session=morning", c.t("الظهر", "Dhuhr"), dhuhr)
            t < asr -> Part(prayerAdhkar, "hisn&id=prayer", evening, asr)
            t < isha -> Part(evening, "adhkar&session=evening", sleep, isha)
            else -> Part(sleep, "hisn&id=sleep", morning, tomorrow["fajr"])
        }
    }
}

/** 6. The dhikr of the time: morning/evening/sleep adhkar now, and what comes next. */
class TimeDhikrWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val v = RemoteViews(context.packageName, if (c.size.wide) R.layout.widget_time_dhikr_wide else R.layout.widget_time_dhikr_small)
        c.frame(v)
        val p = TimeDhikr.at(c) ?: return v
        v.setTextViewText(R.id.now_label, "● " + c.t("الآن", "Now"))
        v.setTextColor(R.id.now_label, c.gold)
        v.setTextViewText(R.id.now_title, p.now)
        v.setTextViewText(R.id.now_hint, c.t("اضغط وابدأ", "Tap to start"))
        v.setTextColor(R.id.now_hint, c.muted)
        val tap = open(context, p.to.substringBefore('&'), "&" + p.to.substringAfter('&', ""))
        if (c.size.wide) {
            v.setTextViewText(R.id.next_label, c.t("بعدها", "Next"))
            v.setTextColor(R.id.next_label, c.muted)
            v.setTextViewText(R.id.next_title, p.next)
            v.setTextViewText(R.id.next_time, if (p.nextAt == null) "" else c.t("من ", "from ") + c.clock(p.nextAt))
            v.setTextColor(R.id.next_time, c.gold)
            v.setOnClickPendingIntent(R.id.now_panel, tap)
        }
        v.setOnClickPendingIntent(R.id.widget_root, tap)
        return v
    }
}

/** 7. Large: the date, the six times, midnight and the last third of the night, the prayer before and after. */
class AllTimesWidget : RattilWidget() {
    override fun draw(context: Context, c: Ctx): RemoteViews {
        val v = RemoteViews(context.packageName, R.layout.widget_all_times)
        c.frame(v)
        WidgetStyle.direction(v, R.id.widget_root, c.ar)
        val json = c.root.toString()
        val md = MediumDay.from(json, c.now) ?: return v
        val day = c.today()
        v.setTextViewText(R.id.all_weekday, md.dayName)
        v.setTextColor(R.id.all_weekday, c.gold)
        v.setTextViewText(R.id.all_day, c.d(day?.optInt("hn")?.toString() ?: ""))
        v.setTextViewText(R.id.all_hijri, c.d("${day?.optString("hm") ?: ""} ${day?.optInt("hy") ?: ""}"))
        v.setTextViewText(R.id.all_greg, c.d(md.gregorian))
        v.setTextColor(R.id.all_greg, c.muted)
        val next = md.next
        for (i in 0 until 6) {
            val t = md.times.getOrNull(i) ?: continue
            val on = next != null && t.first == next.first && (md.iqama || t.third == next.third)
            v.setTextViewText(NAMES[i], t.second)
            v.setTextViewText(TIMES[i], c.clock(t.third))
            val ink = if (on) c.gold else if (t.first == "sunrise") c.muted else Color.parseColor("#F3E9D2")
            v.setTextColor(NAMES[i], ink)
            v.setTextColor(TIMES[i], ink)
            v.setInt(ROWS[i], "setBackgroundResource", if (on) R.drawable.widget_row_on else 0)
        }
        // The night: Maghrib to Fajr (yesterday's Maghrib before today's Fajr).
        val todayT = times(day)
        val fajrToday = todayT["fajr"]
        val (maghrib, fajr) = if (fajrToday != null && c.now < fajrToday) {
            times(c.dayAt(c.now - 86_400_000L))["maghrib"] to fajrToday
        } else {
            todayT["maghrib"] to times(c.dayAt(c.now + 86_400_000L))["fajr"]
        }
        if (maghrib != null && fajr != null && fajr > maghrib) {
            val night = fajr - maghrib
            v.setTextViewText(R.id.all_midnight_name, c.t("منتصف الليل", "Midnight"))
            v.setTextViewText(R.id.all_midnight, c.clock(maghrib + night / 2))
            v.setTextViewText(R.id.all_third_name, c.t("الثلث الأخير", "Last third"))
            v.setTextViewText(R.id.all_third, c.clock(fajr - night / 3))
        }
        for (id in intArrayOf(R.id.all_midnight_name, R.id.all_midnight, R.id.all_third_name, R.id.all_third)) v.setTextColor(id, c.muted)
        // The prayer before (time since) and the next one (countdown).
        val all = ArrayList<Triple<String, String, Long>>()
        for (k in listOf(-1L, 0L)) {
            val d = c.dayAt(c.now + k * 86_400_000L) ?: continue
            val p = d.getJSONArray("p")
            for (j in 0 until p.length()) {
                val e = p.getJSONArray(j)
                all.add(Triple(e.getString(0), e.getString(1), e.getLong(2)))
                if (j == 0 && d.has("sr")) all.add(Triple("sunrise", c.t("الشروق", "Sunrise"), d.getLong("sr")))
            }
        }
        val prev = all.filter { it.third <= c.now }.maxByOrNull { it.third }
        v.setTextViewText(R.id.all_prev_label, c.t("فاتت", "Passed"))
        v.setTextColor(R.id.all_prev_label, c.muted)
        if (prev != null) {
            v.setTextViewText(R.id.all_prev_name, prev.second)
            v.setChronometer(R.id.all_prev_time, SystemClock.elapsedRealtime() - (c.now - prev.third), null, true)
            v.setTextColor(R.id.all_prev_time, c.muted)
        }
        v.setTextViewText(R.id.all_next_label, c.t("القادمة", "Next"))
        v.setTextColor(R.id.all_next_label, c.gold)
        if (next != null) {
            v.setTextViewText(R.id.all_next_name, next.second)
            v.setChronometer(R.id.all_next_time, SystemClock.elapsedRealtime() + (next.third - c.now), null, true)
            v.setChronometerCountDown(R.id.all_next_time, true)
            v.setTextColor(R.id.all_next_time, c.gold)
        }
        v.setOnClickPendingIntent(R.id.widget_root, open(context, "prayer"))
        return v
    }

    companion object {
        private val NAMES = intArrayOf(R.id.all_name_0, R.id.all_name_1, R.id.all_name_2, R.id.all_name_3, R.id.all_name_4, R.id.all_name_5)
        private val TIMES = intArrayOf(R.id.all_time_0, R.id.all_time_1, R.id.all_time_2, R.id.all_time_3, R.id.all_time_4, R.id.all_time_5)
        private val ROWS = intArrayOf(R.id.all_row_0, R.id.all_row_1, R.id.all_row_2, R.id.all_row_3, R.id.all_row_4, R.id.all_row_5)
    }
}
