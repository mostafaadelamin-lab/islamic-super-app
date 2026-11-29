// Widgets for iOS (WidgetKit):
// - small (home screen) and lock screen (owner 2026-11-22, no circle): three lines, the next
//   prayer, its time and the countdown;
// - medium (home screen, layout from the owner's screenshot 2026-11-22): the six times with
//   the next prayer in gold on one side, and a panel with the day name, the Hijri and
//   Gregorian dates, the next prayer and its countdown on the other.
// Colours: the user's colour style in the app ("pal": madinah by default, or emerald).
// Data: "rattil.widget" in the App Group group.org.rattil.app, written by
// lib/data/home_widget_sync.dart (seven days of prayer times).
// Setup in Xcode (one time, on a Mac): see README.md in this folder.
import SwiftUI
import WidgetKit

struct PrayerTime {
  let key: String
  let name: String
  let at: Date
}

struct PrayerEntry: TimelineEntry {
  let date: Date
  let hijri: String
  let name: String
  let next: Date?
  let previous: Date?
  let arabic: Bool
  var nextKey: String = ""
  /// Today's six times (Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha) for the medium widget.
  var today: [PrayerTime] = []
  var clock12: Bool = true
  var palette: String = "madinah"
  /// Between the adhan of [nextKey] and its iqama: [next] is the iqama (owner 2026-11-22).
  var iqama: Bool = false
}

struct Payload: Decodable {
  struct Day: Decodable {
    let d: String
    let h: String
    let p: [[Value]]
    let sr: Double?
    /// Iqama instants (ms), same order as [p]; absent when the iqama alert is off.
    let iq: [Double]?
    /// Hijri day, month name and year (2026-11-29, for the Hijri date widget).
    let hn: Int?
    let hm: String?
    let hy: Int?
  }
  enum Value: Decodable {
    case s(String), n(Double)
    init(from decoder: Decoder) throws {
      let c = try decoder.singleValueContainer()
      if let x = try? c.decode(Double.self) { self = .n(x) } else { self = .s(try c.decode(String.self)) }
    }
  }
  let lang: String
  let c12: Bool?
  let pal: String?
  let days: [Day]
  // The seven widgets of 2026-11-29 (RattilWidgets.swift reads these).
  /// Ayahs [text, surah name, ayah, surah] for the small and the medium widget.
  let ays: [[Value]]?
  let aym: [[Value]]?
  /// Adhkar [text, count].
  let dk: [[Value]]?
  /// Last page read: surah name, surah, ayah, page, juz.
  let mu: Mushaf?
  /// The khatma plan: wirds done, wirds, day, today's pages, percent.
  let kh: Khatma?
  /// [key, name, date, date] of Ramadan, Eid al-Fitr and Eid al-Adha.
  let ss: [[String]]?

  struct Mushaf: Decodable {
    let sn: String
    let s: Int
    let a: Int
    let pg: Int
    let j: Int
  }
  struct Khatma: Decodable {
    let d: Int
    let w: Int
    let day: Int
    let f: Int
    let t: Int
    let pct: Int
  }
}

struct Provider: TimelineProvider {
  static func loadPayload() -> Payload? {
    let defaults = UserDefaults(suiteName: "group.org.rattil.app")
    guard let raw = defaults?.string(forKey: "rattil.widget"), let data = raw.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(Payload.self, from: data)
  }

  private func load() -> Payload? {
    let defaults = UserDefaults(suiteName: "group.org.rattil.app")
    guard let raw = defaults?.string(forKey: "rattil.widget"), let data = raw.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(Payload.self, from: data)
  }

  /// Every prayer as (name, time, Hijri date of its day, key), in order.
  private func prayers(_ p: Payload) -> [(String, Date, String, String)] {
    var out: [(String, Date, String, String)] = []
    for d in p.days {
      for e in d.p where e.count == 3 {
        if case .s(let key) = e[0], case .s(let name) = e[1], case .n(let ms) = e[2] {
          out.append((name, Date(timeIntervalSince1970: ms / 1000), d.h, key))
        }
      }
    }
    return out
  }

  /// Between an adhan and its iqama at [date]: (prayer name, iqama time, adhan time, key).
  private func iqamaWait(_ p: Payload, at date: Date) -> (String, Date, Date, String)? {
    for d in p.days {
      guard let iq = d.iq, iq.count == d.p.count else { continue }
      for (j, e) in d.p.enumerated() where e.count == 3 {
        if case .s(let key) = e[0], case .s(let name) = e[1], case .n(let ms) = e[2] {
          let adhan = Date(timeIntervalSince1970: ms / 1000)
          let at = Date(timeIntervalSince1970: iq[j] / 1000)
          if adhan <= date && date < at { return (name, at, adhan, key) }
        }
      }
    }
    return nil
  }

  /// The six times of [day] (sunrise after Fajr).
  private func six(_ day: Payload.Day?, arabic: Bool) -> [PrayerTime] {
    guard let day = day else { return [] }
    var out: [PrayerTime] = []
    for e in day.p where e.count == 3 {
      if case .s(let key) = e[0], case .s(let name) = e[1], case .n(let ms) = e[2] {
        out.append(PrayerTime(key: key, name: name, at: Date(timeIntervalSince1970: ms / 1000)))
        if key == "fajr", let sr = day.sr {
          out.append(PrayerTime(key: "sunrise", name: arabic ? "الشروق" : "Sunrise", at: Date(timeIntervalSince1970: sr / 1000)))
        }
      }
    }
    return out
  }

  private func entry(at date: Date, _ p: Payload?) -> PrayerEntry {
    guard let p = p else {
      return PrayerEntry(date: date, hijri: "", name: "", next: nil, previous: nil, arabic: true)
    }
    let all = prayers(p)
    let idx = all.firstIndex { $0.1 > date }
    let next = idx.map { all[$0] }
    let prev = idx.flatMap { $0 > 0 ? all[$0 - 1].1 : nil }
    let fmt = DateFormatter()
    fmt.dateFormat = "yyyy-MM-dd"
    let today = fmt.string(from: date)
    let todayDay = p.days.first { $0.d == today }
    let hijri = todayDay?.h ?? next?.2 ?? ""
    let arabic = p.lang != "en"
    if let w = iqamaWait(p, at: date) {
      return PrayerEntry(
        date: date, hijri: hijri, name: (arabic ? "إقامة " : "Iqama ") + w.0, next: w.1, previous: w.2,
        arabic: arabic, nextKey: w.3, today: six(todayDay, arabic: arabic), clock12: p.c12 ?? true,
        palette: p.pal ?? "madinah", iqama: true)
    }
    return PrayerEntry(
      date: date, hijri: hijri, name: next?.0 ?? "", next: next?.1, previous: prev, arabic: arabic,
      nextKey: next?.3 ?? "", today: six(todayDay, arabic: arabic), clock12: p.c12 ?? true,
      palette: p.pal ?? "madinah")
  }

  func placeholder(in context: Context) -> PrayerEntry { entry(at: Date(), nil) }

  func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
    completion(entry(at: Date(), load()))
  }

  /// One entry now, one every hour for 6 hours (the date changes at midnight) and one at each
  /// prayer (the next prayer and the gold highlight move). The countdowns run by themselves.
  func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
    let p = load()
    let now = Date()
    var dates = (0..<7).map { now.addingTimeInterval(Double($0) * 3600) }
    if let p = p {
      dates += prayers(p).map { $0.1 }.filter { $0 > now && $0 < now.addingTimeInterval(6 * 3600) }
      let iqamas = p.days.flatMap { $0.iq ?? [] }.map { Date(timeIntervalSince1970: $0 / 1000) }
      dates += iqamas.filter { $0 > now && $0 < now.addingTimeInterval(6 * 3600) }
    }
    let entries = dates.sorted().map { entry(at: $0, p) }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

/// Small home-screen widget and the lock-screen widgets: the next prayer, its time and the countdown.
struct PrayerNextView: View {
  let entry: PrayerEntry
  /// Home screen: our colours; lock screen: the system tints the text, no background.
  var home: Bool = false

  var body: some View {
    let style = Style(entry.palette)
    VStack(spacing: home ? 2 : 0) {
      Text(entry.name).font(.system(size: home ? 16 : 13)).lineLimit(1).minimumScaleFactor(0.7)
        .opacity(home ? 0.9 : 1)
      if let next = entry.next {
        Text(clock(next, entry)).font(.system(size: home ? 24 : 16, weight: .bold)).lineLimit(1)
          .minimumScaleFactor(0.6)
        Text(next, style: .timer).font(.system(size: home ? 18 : 15).monospacedDigit())
          .multilineTextAlignment(.center).lineLimit(1).minimumScaleFactor(0.6)
          .foregroundColor(home ? style.gold : nil)
      } else {
        Text(entry.arabic ? "افتح التطبيق" : "Open the app").font(.system(size: 12))
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .foregroundColor(home ? Color.white : nil)
    .padding(home ? 8 : 0)
    .modifier(OldBackground(style: style, on: home))
  }
}

/// The colour style's two background colours (heroTop, heroDeep) and its gold, from design_tokens.dart.
struct Style {
  let top: Color
  let deep: Color
  let gold: Color
  init(_ id: String) {
    if id == "emerald" {
      top = Color(red: 0x0F / 255, green: 0x6B / 255, blue: 0x50 / 255)
      deep = Color(red: 0x06 / 255, green: 0x2E / 255, blue: 0x23 / 255)
      gold = Color(red: 0xD4 / 255, green: 0xAF / 255, blue: 0x5A / 255)
    } else {
      top = Color(red: 0x1D / 255, green: 0x3A / 255, blue: 0x64 / 255)
      deep = Color(red: 0x0A / 255, green: 0x18 / 255, blue: 0x30 / 255)
      gold = Color(red: 0xD9 / 255, green: 0xB2 / 255, blue: 0x5E / 255)
    }
  }
  var background: LinearGradient {
    LinearGradient(colors: [top, deep], startPoint: .topLeading, endPoint: .bottomTrailing)
  }
}

/// "5:22 ص" / "5:22 AM" (12 h) or "05:22" (24 h), with Arabic digits in Arabic.
func clock(_ d: Date, _ e: PrayerEntry, suffix: Bool = true) -> String {
  let f = DateFormatter()
  f.locale = Locale(identifier: e.arabic ? "ar" : "en_US_POSIX")
  f.dateFormat = e.clock12 ? (suffix ? "h:mm a" : "h:mm") : "HH:mm"
  return f.string(from: d)
}

func dateText(_ d: Date, _ format: String, arabic: Bool) -> String {
  let f = DateFormatter()
  f.locale = Locale(identifier: arabic ? "ar" : "en_US")
  f.calendar = Calendar(identifier: .gregorian)
  f.dateFormat = format
  return f.string(from: d)
}

func arabicDigits(_ s: String, _ arabic: Bool) -> String {
  guard arabic else { return s }
  return String(s.map { c in
    if let v = c.wholeNumberValue, c.isASCII { return Character(UnicodeScalar(0x0660 + v)!) }
    return c
  })
}

/// Before iOS 17 the view draws its own background; from iOS 17 the widget's container background
/// does (see PrayerWidget below), so it fills the whole widget.
private struct OldBackground: ViewModifier {
  let style: Style
  let on: Bool
  func body(content: Content) -> some View {
    if #available(iOS 17.0, *) {
      content
    } else if on {
      content.background(style.background)
    } else {
      content
    }
  }
}

/// iOS 17+: the colour style on the home screen, nothing on the lock screen.
struct PrayerContainerBackground: View {
  @Environment(\.widgetFamily) var family
  let entry: PrayerEntry
  var body: some View {
    switch family {
    case .systemSmall, .systemMedium:
      Style(entry.palette).background
    default:
      Color.clear
    }
  }
}

/// Wide home-screen widget: the six times (the next one in gold) and the day panel.
struct PrayerMediumView: View {
  let entry: PrayerEntry

  var body: some View {
    let style = Style(entry.palette)
    HStack(spacing: 8) {
      VStack(spacing: 0) {
        ForEach(Array(entry.today.enumerated()), id: \.offset) { _, t in
          let on = t.key == entry.nextKey
            && (entry.iqama || entry.next.map { abs($0.timeIntervalSince(t.at)) < 1 } == true)
          HStack {
            Text(t.name).lineLimit(1)
            Spacer(minLength: 4)
            Text(clock(t.at, entry)).lineLimit(1)
          }
          .font(.system(size: 14, weight: on ? .bold : .regular))
          .minimumScaleFactor(0.7)
          .foregroundColor(on ? style.gold : .white)
          .frame(maxHeight: .infinity)
        }
      }
      .padding(.horizontal, 8)
      .frame(maxWidth: .infinity)
      VStack(spacing: 2) {
        Text(dateText(entry.date, "EEEE", arabic: entry.arabic)).font(.system(size: 15, weight: .bold))
        Text(arabicDigits(entry.hijri, entry.arabic) + (entry.arabic ? " هـ" : " AH")).font(.system(size: 12))
          .opacity(0.85)
        Text(dateText(entry.date, "d MMMM yyyy", arabic: entry.arabic)).font(.system(size: 12)).opacity(0.85)
        if let next = entry.next {
          Text(entry.name).font(.system(size: 14, weight: .bold)).padding(.top, 8)
          Text(next, style: .timer).font(.system(size: 20, weight: .bold).monospacedDigit())
            .foregroundColor(style.gold).multilineTextAlignment(.center)
        }
      }
      .lineLimit(1)
      .minimumScaleFactor(0.7)
      .padding(6)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.09)))
    }
    .foregroundColor(.white)
    .padding(10)
    .modifier(OldBackground(style: style, on: true))
    .environment(\.layoutDirection, entry.arabic ? .rightToLeft : .leftToRight)
    .environment(\.locale, Locale(identifier: entry.arabic ? "ar" : "en"))
  }
}

/// Lock-screen widgets (iOS 16+), owner 2026-11-22: plain text, no circle.
@available(iOS 16.0, *)
struct PrayerLockView: View {
  @Environment(\.widgetFamily) var family
  let entry: PrayerEntry

  var body: some View {
    switch family {
    case .accessoryInline:
      Text("\(entry.name) \(entry.next.map { clock($0, entry) } ?? "")")
    default:
      PrayerNextView(entry: entry)
    }
  }
}

/// Picks the view for the widget size the user placed.
struct PrayerWidgetEntryView: View {
  @Environment(\.widgetFamily) var family
  let entry: PrayerEntry

  var body: some View {
    switch family {
    case .systemMedium:
      PrayerMediumView(entry: entry)
    case .systemSmall:
      PrayerNextView(entry: entry, home: true)
        .environment(\.locale, Locale(identifier: entry.arabic ? "ar" : "en"))
    default:
      if #available(iOS 16.0, *) {
        PrayerLockView(entry: entry)
          .environment(\.locale, Locale(identifier: entry.arabic ? "ar" : "en"))
          .environment(\.layoutDirection, entry.arabic ? .rightToLeft : .leftToRight)
      } else {
        PrayerNextView(entry: entry, home: true)
      }
    }
  }
}

private var families: [WidgetFamily] {
  var f: [WidgetFamily] = [.systemSmall, .systemMedium]
  if #available(iOS 16.0, *) {
    f += [.accessoryRectangular, .accessoryCircular, .accessoryInline]
  }
  return f
}

struct PrayerWidget: Widget {
  let kind = "PrayerWidget"
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider()) { entry in
      if #available(iOS 17.0, *) {
        PrayerWidgetEntryView(entry: entry).containerBackground(for: .widget) {
          PrayerContainerBackground(entry: entry)
        }
      } else {
        PrayerWidgetEntryView(entry: entry)
      }
    }
    .configurationDisplayName("رتّل وصلِّ")
    .description("مواعيد الصلاة والصلاة القادمة · Prayer times and the next prayer")
    .supportedFamilies(families)
  }
}

// MARK: - The seven widgets of 2026-11-29 -------------------------------------------------------------
// Owner approved the mockups (project-files _sync/new-widgets): Hijri date, ayah, dhikr, Mushaf + khatma,
// Ramadan and the Eids, the dhikr of the time, all the times (large). Our own design in the user's colour
// style, same data file as the prayer widget. Android: RattilWidgets.kt (keep the two in step).
// A tap opens the page (rattil://widget?homeWidget=1&to=..., read by lib/data/shortcuts.dart).

/// One moment of the new widgets: everything is worked out from the data at [date].
struct RattilEntry: TimelineEntry {
  let date: Date
  let payload: Payload?
  var arabic: Bool { payload?.lang != "en" }
  var palette: String { payload?.pal ?? "madinah" }
  var c12: Bool { payload?.c12 ?? true }
  func t(_ ar: String, _ en: String) -> String { arabic ? ar : en }
  func d(_ s: String) -> String { arabicDigits(s, arabic) }
  func clockText(_ at: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: arabic ? "ar" : "en_US_POSIX")
    f.dateFormat = c12 ? "h:mm a" : "HH:mm"
    return f.string(from: at)
  }
  /// The "days" entry of the local date of [at].
  func day(_ at: Date) -> Payload.Day? {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    let key = f.string(from: at)
    return payload?.days.first { $0.d == key }
  }
  /// key → time of [day] (fajr, sunrise, dhuhr, asr, maghrib, isha) with the names.
  func times(_ day: Payload.Day?) -> [(key: String, name: String, at: Date)] {
    guard let day = day else { return [] }
    var out: [(key: String, name: String, at: Date)] = []
    for e in day.p where e.count == 3 {
      if case .s(let key) = e[0], case .s(let name) = e[1], case .n(let ms) = e[2] {
        out.append((key, name, Date(timeIntervalSince1970: ms / 1000)))
        if key == "fajr", let sr = day.sr {
          out.append(("sunrise", t("الشروق", "Sunrise"), Date(timeIntervalSince1970: sr / 1000)))
        }
      }
    }
    return out
  }
  /// Hours since 1970 (local), so the ayah and the dhikr turn every hour.
  var hourIndex: Int {
    let off = TimeZone.current.secondsFromGMT(for: date)
    return Int((date.timeIntervalSince1970 + Double(off)) / 3600)
  }
}

private func str(_ v: Payload.Value?) -> String {
  if case .s(let s)? = v { return s }
  if case .n(let n)? = v { return String(Int(n)) }
  return ""
}

private func num(_ v: Payload.Value?) -> Int {
  if case .n(let n)? = v { return Int(n) }
  return 0
}

private func widgetLink(_ to: String, _ args: String = "") -> URL {
  URL(string: "rattil://widget?homeWidget=1&to=\(to)\(args)")!
}

/// One entry an hour for a day, plus every prayer time and the start of Duha (the dhikr of the time).
struct RattilProvider: TimelineProvider {
  func placeholder(in context: Context) -> RattilEntry { RattilEntry(date: Date(), payload: nil) }

  func getSnapshot(in context: Context, completion: @escaping (RattilEntry) -> Void) {
    completion(RattilEntry(date: Date(), payload: Provider.loadPayload()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<RattilEntry>) -> Void) {
    let p = Provider.loadPayload()
    let now = Date()
    let cal = Calendar.current
    let hour = cal.dateInterval(of: .hour, for: now)?.start ?? now
    var dates = [now] + (1...24).map { hour.addingTimeInterval(Double($0) * 3600) }
    let end = now.addingTimeInterval(24 * 3600)
    for d in p?.days ?? [] {
      for e in d.p where e.count == 3 {
        if case .n(let ms) = e[2] { dates.append(Date(timeIntervalSince1970: ms / 1000)) }
      }
      if let sr = d.sr {
        dates.append(Date(timeIntervalSince1970: sr / 1000))
        dates.append(Date(timeIntervalSince1970: sr / 1000 + TimeDhikr.duhaAfterSunrise))
      }
    }
    let entries = Set(dates.filter { $0 >= now && $0 <= end }).sorted().map { RattilEntry(date: $0, payload: p) }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}

private let ink = Color(red: 0xF3 / 255, green: 0xE9 / 255, blue: 0xD2 / 255)

private func muted(_ palette: String) -> Color {
  palette == "emerald"
    ? Color(red: 0xB5 / 255, green: 0xD3 / 255, blue: 0xC6 / 255)
    : Color(red: 0xAF / 255, green: 0xC0 / 255, blue: 0xDA / 255)
}

/// The colour style's gradient with a thin gold line inside and our star ornament in a corner.
struct RattilBackground: View {
  let palette: String
  var star: Bool = false
  var body: some View {
    let style = Style(palette)
    ZStack {
      style.background
      ContainerRelativeShape().inset(by: 6).stroke(style.gold.opacity(0.35), lineWidth: 1)
      if star {
        StarOrnament().stroke(style.gold.opacity(0.16), lineWidth: 1.6)
          .frame(width: 96, height: 96)
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
          .offset(x: -40, y: 40)
      }
    }
  }
}

/// Our own simple ornament: two overlapping squares and a circle.
struct StarOrnament: Shape {
  func path(in r: CGRect) -> Path {
    var p = Path()
    let c = CGPoint(x: r.midX, y: r.midY)
    let h = r.width * 0.32
    p.addRect(CGRect(x: c.x - h, y: c.y - h, width: 2 * h, height: 2 * h))
    let k = h * 1.414
    p.move(to: CGPoint(x: c.x, y: c.y - k))
    p.addLine(to: CGPoint(x: c.x + k, y: c.y))
    p.addLine(to: CGPoint(x: c.x, y: c.y + k))
    p.addLine(to: CGPoint(x: c.x - k, y: c.y))
    p.closeSubpath()
    p.addEllipse(in: CGRect(x: c.x - r.width * 0.18, y: c.y - r.width * 0.18, width: r.width * 0.36, height: r.width * 0.36))
    return p
  }
}

/// Background (iOS 17 container background with the system's margins, or drawn with our own padding
/// before iOS 17), direction and language for every new widget.
struct RattilFrame<Content: View>: View {
  let entry: RattilEntry
  var star: Bool = false
  let content: Content
  init(_ entry: RattilEntry, star: Bool = false, @ViewBuilder content: () -> Content) {
    self.entry = entry
    self.star = star
    self.content = content()
  }
  var body: some View {
    let v = content
      .foregroundColor(ink)
      .environment(\.layoutDirection, entry.arabic ? .rightToLeft : .leftToRight)
      .environment(\.locale, Locale(identifier: entry.arabic ? "ar" : "en"))
    if #available(iOS 17.0, *) {
      v.containerBackground(for: .widget) { RattilBackground(palette: entry.palette, star: star) }
    } else {
      v.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RattilBackground(palette: entry.palette, star: star))
    }
  }
}

private struct Pill: ViewModifier {
  let gold: Color?
  func body(content: Content) -> some View {
    content.background(
      RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.09))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold?.opacity(0.45) ?? .clear, lineWidth: 1))
    )
  }
}

private func noData(_ e: RattilEntry) -> some View {
  Text(e.t("افتح التطبيق", "Open the app")).font(.system(size: 13))
}

// 1. Hijri date
struct HijriDateView: View {
  let entry: RattilEntry
  var body: some View {
    let style = Style(entry.palette)
    RattilFrame(entry, star: true) {
      if let day = entry.day(entry.date), let hn = day.hn {
        VStack(spacing: 1) {
          Text(day.hm ?? "").font(.system(size: 15, weight: .semibold)).foregroundColor(style.gold)
          Text(entry.d(String(hn))).font(.system(size: 54, weight: .bold)).minimumScaleFactor(0.6)
          Text(entry.d("\(day.hy ?? 0) \(entry.t("هـ", "AH")) · ") + dateText(entry.date, "d MMMM", arabic: entry.arabic))
            .font(.system(size: 12)).foregroundColor(muted(entry.palette))
          Text(dateText(entry.date, "EEEE", arabic: entry.arabic)).font(.system(size: 16, weight: .bold)).padding(.top, 2)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
      } else {
        noData(entry)
      }
    }
    .widgetURL(widgetLink("prayer"))
  }
}

// 2. Ayah (KFGQPC text in the Mushaf font, bundled in this extension: KFGQPC-HAFS-Uthmanic-v22.ttf)
struct AyahView: View {
  @Environment(\.widgetFamily) var family
  let entry: RattilEntry
  var body: some View {
    let wide = family != .systemSmall
    let list = ((wide ? entry.payload?.aym : nil) ?? entry.payload?.ays) ?? []
    let e = list.isEmpty ? nil : list[entry.hourIndex % list.count]
    RattilFrame(entry) {
      if let e = e, e.count >= 4 {
        VStack(spacing: 6) {
          Text(str(e[0]))
            .font(.custom("KFGQPCHAFSUthmanicScript-Regula", size: wide ? 22 : 21))
            .multilineTextAlignment(.center).lineSpacing(4).minimumScaleFactor(0.45)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
          Text(entry.d("\(str(e[1])) · \(num(e[2]))")).font(.system(size: 12)).foregroundColor(Style(entry.palette).gold)
        }
      } else {
        noData(entry)
      }
    }
    .widgetURL(e.map { widgetLink("ayah", "&s=\(num($0.count >= 4 ? $0[3] : nil))&a=\(num($0.count >= 3 ? $0[2] : nil))") } ?? widgetLink("quran"))
  }
}

private func timesWord(_ n: Int, _ arabic: Bool) -> String {
  if !arabic { return n == 1 ? "time" : "times" }
  switch n {
  case 1: return "مرة"
  case 2: return "مرتان"
  case 3...10: return "مرات"
  default: return "مرة"
  }
}

// 3. Dhikr
struct DhikrView: View {
  @Environment(\.widgetFamily) var family
  let entry: RattilEntry
  var body: some View {
    let style = Style(entry.palette)
    let all = entry.payload?.dk ?? []
    let wide = family != .systemSmall
    let list = wide ? all : all.filter { str($0.first).count <= 40 }
    let e = list.isEmpty ? nil : list[entry.hourIndex % list.count]
    RattilFrame(entry) {
      if let e = e {
        if wide {
          HStack(spacing: 14) {
            Text(str(e.first)).font(.system(size: 18, weight: .semibold)).multilineTextAlignment(.center)
              .lineSpacing(5).minimumScaleFactor(0.6).frame(maxWidth: .infinity)
            VStack(spacing: 2) {
              Text(entry.d(String(num(e.count > 1 ? e[1] : nil)))).font(.system(size: 26, weight: .bold)).foregroundColor(style.gold)
              Text(timesWord(num(e.count > 1 ? e[1] : nil), entry.arabic)).font(.system(size: 11)).foregroundColor(muted(entry.palette))
            }
            .frame(width: 70).frame(maxHeight: .infinity).modifier(Pill(gold: nil))
          }
        } else {
          VStack(spacing: 8) {
            Text(entry.t("ذِكر", "Dhikr")).font(.system(size: 12)).foregroundColor(style.gold)
            Text(str(e.first)).font(.system(size: 18, weight: .semibold)).multilineTextAlignment(.center)
              .lineSpacing(4).minimumScaleFactor(0.6)
            Text(entry.t("اضغط للتسبيح", "Tap to count")).font(.system(size: 11)).foregroundColor(muted(entry.palette))
          }
        }
      } else {
        noData(entry)
      }
    }
    .widgetURL(widgetLink("tasbih"))
  }
}

// 4. Mushaf: last page + khatma
struct MushafView: View {
  @Environment(\.widgetFamily) var family
  let entry: RattilEntry
  var body: some View {
    let style = Style(entry.palette)
    let mu = entry.payload?.mu
    let kh = entry.payload?.kh
    let surah = mu?.sn ?? entry.t("الفاتحة", "Al-Fatihah")
    let page = mu?.pg ?? 1
    let label = mu == nil ? entry.t("ابدأ القراءة", "Start reading") : entry.t("آخر صفحة", "Last page")
    let open = widgetLink("mushaf", "&s=\(mu?.s ?? 1)&a=\(mu?.a ?? 1)")
    RattilFrame(entry) {
      if family == .systemSmall {
        VStack(alignment: .leading, spacing: 4) {
          HStack {
            Text(entry.t("المصحف", "Mushaf")).font(.system(size: 13, weight: .semibold)).foregroundColor(style.gold)
            Spacer()
            Text(label).font(.system(size: 11)).foregroundColor(muted(entry.palette))
          }
          Spacer(minLength: 0)
          Text(surah).font(.system(size: 24, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
          Text(entry.d(entry.t("صفحة \(page)", "Page \(page)"))).font(.system(size: 12)).foregroundColor(muted(entry.palette))
          Spacer(minLength: 0)
          if let kh = kh {
            HStack {
              Text(entry.t("الختمة", "Khatma")).font(.system(size: 11)).foregroundColor(muted(entry.palette))
              Spacer()
              Text(entry.d("\(kh.d) / \(kh.w)")).font(.system(size: 11)).foregroundColor(style.gold)
            }
            ProgressBar(value: Double(kh.pct) / 100, gold: style.gold)
          }
        }
        .widgetURL(open)
      } else {
        HStack(spacing: 12) {
          Link(destination: open) {
            VStack(alignment: .leading, spacing: 0) {
              Text(label).font(.system(size: 11)).foregroundColor(muted(entry.palette))
              Spacer(minLength: 0)
              Text(surah).font(.system(size: 28, weight: .bold)).lineLimit(1).minimumScaleFactor(0.6)
              Spacer(minLength: 0)
              Text(entry.d(entry.t("صفحة \(page) · الجزء \(mu?.j ?? 1)", "Page \(page) · Juz \(mu?.j ?? 1)")))
                .font(.system(size: 12)).foregroundColor(style.gold).lineLimit(1).minimumScaleFactor(0.7)
            }
            .padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading).modifier(Pill(gold: nil))
          }
          Link(destination: widgetLink("khatma")) {
            VStack(alignment: .leading, spacing: 0) {
              HStack {
                Text(entry.t("الختمة", "Khatma")).font(.system(size: 13, weight: .semibold)).foregroundColor(style.gold)
                Spacer()
                if let kh = kh { Text(entry.d(entry.t("اليوم \(kh.day)", "Day \(kh.day)"))).font(.system(size: 12)) }
              }
              Spacer(minLength: 0)
              if let kh = kh {
                Text(entry.d(entry.t("ورد اليوم: صفحة \(kh.f) إلى \(kh.t)", "Today: pages \(kh.f)–\(kh.t)")))
                  .font(.system(size: 12)).lineLimit(2).minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                ProgressBar(value: Double(kh.pct) / 100, gold: style.gold)
                HStack {
                  Text(entry.d(entry.t("\(kh.d) من \(kh.w) يوم", "\(kh.d) of \(kh.w) days")))
                  Spacer()
                  Text(entry.d("\(kh.pct)") + (entry.arabic ? "٪" : "%"))
                }
                .font(.system(size: 11)).foregroundColor(muted(entry.palette)).padding(.top, 4)
              } else {
                Text(entry.t("ابدأ خطة ختمة", "Start a khatma plan")).font(.system(size: 13))
                Spacer(minLength: 0)
              }
            }
            .padding(.vertical, 4).frame(maxWidth: .infinity, maxHeight: .infinity)
          }
        }
      }
    }
  }
}

struct ProgressBar: View {
  let value: Double
  let gold: Color
  var body: some View {
    GeometryReader { g in
      ZStack(alignment: .leading) {
        Capsule().fill(Color.white.opacity(0.12))
        Capsule().fill(gold).frame(width: max(6, g.size.width * min(1, max(0, value))))
      }
    }
    .frame(height: 6)
  }
}

// 5. Ramadan and the Eids
struct SeasonsView: View {
  @Environment(\.widgetFamily) var family
  let entry: RattilEntry

  /// Days from today to the first date not passed, or nil.
  private func left(_ row: [String]) -> Int? {
    let f = DateFormatter()
    f.calendar = Calendar(identifier: .gregorian)
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    let cal = Calendar(identifier: .gregorian)
    let today = cal.startOfDay(for: entry.date)
    for s in row.dropFirst(2) {
      if let d = f.date(from: s) {
        let n = cal.dateComponents([.day], from: today, to: cal.startOfDay(for: d)).day ?? -1
        if n >= 0 { return n }
      }
    }
    return nil
  }

  private func count(_ n: Int?) -> String {
    guard let n = n else { return "—" }
    return n == 0 ? entry.t("اليوم", "Today") : entry.d(String(n))
  }

  var body: some View {
    let style = Style(entry.palette)
    let rows = Array((entry.payload?.ss ?? []).prefix(3))
    RattilFrame(entry) {
      if rows.isEmpty {
        noData(entry)
      } else if family == .systemSmall {
        VStack(spacing: 8) {
          ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
            HStack {
              Text(r.count > 1 ? r[1] : "").font(.system(size: 14))
              Spacer()
              Text(count(left(r))).font(.system(size: 21, weight: .bold)).foregroundColor(style.gold)
            }
          }
          Text(entry.t("يوم متبقي (تقريبي)", "days left (approx.)")).font(.system(size: 10)).foregroundColor(muted(entry.palette))
        }
        .lineLimit(1).minimumScaleFactor(0.7)
      } else {
        HStack(spacing: 8) {
          ForEach(Array(rows.enumerated()), id: \.offset) { _, r in
            let n = left(r)
            VStack(spacing: 2) {
              Text(r.count > 1 ? r[1] : "").font(.system(size: 13))
              Text(count(n)).font(.system(size: 36, weight: .bold)).foregroundColor(style.gold)
              Text(n == 0 ? "" : entry.t("يوم", "days")).font(.system(size: 11)).foregroundColor(muted(entry.palette))
            }
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, maxHeight: .infinity).modifier(Pill(gold: nil))
          }
        }
      }
    }
    .widgetURL(widgetLink("home"))
  }
}

// 6. The dhikr of the time (same rules as TimeDhikr in RattilWidgets.kt)
enum TimeDhikr {
  /// Duha starts a quarter of an hour after sunrise.
  static let duhaAfterSunrise: Double = 15 * 60

  struct Part {
    let now: String
    let to: String
    let next: String
    let nextAt: Date?
  }

  static func at(_ e: RattilEntry) -> Part? {
    var today: [String: Date] = [:]
    for x in e.times(e.day(e.date)) { today[x.key] = x.at }
    var tomorrow: [String: Date] = [:]
    for x in e.times(e.day(e.date.addingTimeInterval(86400))) { tomorrow[x.key] = x.at }
    guard let fajr = today["fajr"], let sunrise = today["sunrise"], let dhuhr = today["dhuhr"],
      let asr = today["asr"], let isha = today["isha"] else { return nil }
    let duha = sunrise.addingTimeInterval(duhaAfterSunrise)
    let morning = e.t("أذكار الصباح", "Morning adhkar")
    let evening = e.t("أذكار المساء", "Evening adhkar")
    let sleep = e.t("أذكار النوم", "Sleep adhkar")
    let duhaName = e.t("صلاة الضحى", "Duha prayer")
    let t = e.date
    if t < fajr { return Part(now: sleep, to: "hisn&id=sleep", next: morning, nextAt: fajr) }
    if t < duha { return Part(now: morning, to: "adhkar&session=morning", next: duhaName, nextAt: duha) }
    if t < dhuhr { return Part(now: duhaName, to: "adhkar&session=morning", next: e.t("الظهر", "Dhuhr"), nextAt: dhuhr) }
    if t < asr {
      return Part(now: e.t("أذكار بعد الصلاة", "After-prayer adhkar"), to: "hisn&id=prayer", next: evening, nextAt: asr)
    }
    if t < isha { return Part(now: evening, to: "adhkar&session=evening", next: sleep, nextAt: isha) }
    return Part(now: sleep, to: "hisn&id=sleep", next: morning, nextAt: tomorrow["fajr"])
  }
}

struct TimeDhikrView: View {
  @Environment(\.widgetFamily) var family
  let entry: RattilEntry
  var body: some View {
    let style = Style(entry.palette)
    let p = TimeDhikr.at(entry)
    let link = p.map { pt -> URL in
      let parts = pt.to.split(separator: "&", maxSplits: 1).map(String.init)
      return widgetLink(parts[0], parts.count > 1 ? "&" + parts[1] : "")
    } ?? widgetLink("adhkar")
    RattilFrame(entry) {
      if let p = p {
        HStack(spacing: 12) {
          VStack(alignment: .leading, spacing: 0) {
            Text("● " + entry.t("الآن", "Now")).font(.system(size: 12, weight: .semibold)).foregroundColor(style.gold)
            Spacer(minLength: 0)
            Text(p.now).font(.system(size: 22, weight: .bold)).lineLimit(2).minimumScaleFactor(0.6)
            Spacer(minLength: 0)
            Text(entry.t("اضغط وابدأ", "Tap to start")).font(.system(size: 12)).foregroundColor(muted(entry.palette))
          }
          .padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
          .modifier(Pill(gold: style.gold))
          if family != .systemSmall {
            VStack(alignment: .leading, spacing: 0) {
              Text(entry.t("بعدها", "Next")).font(.system(size: 12)).foregroundColor(muted(entry.palette))
              Spacer(minLength: 0)
              Text(p.next).font(.system(size: 16, weight: .semibold)).lineLimit(2).minimumScaleFactor(0.7)
              Spacer(minLength: 0)
              if let at = p.nextAt {
                Text(entry.t("من ", "from ") + entry.clockText(at)).font(.system(size: 13)).foregroundColor(style.gold)
              }
            }
            .padding(.vertical, 8).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
          }
        }
      } else {
        noData(entry)
      }
    }
    .widgetURL(link)
  }
}

// 7. All the times (large)
struct AllTimesView: View {
  let entry: RattilEntry
  var body: some View {
    let style = Style(entry.palette)
    let day = entry.day(entry.date)
    let today = entry.times(day)
    let yesterday = entry.times(entry.day(entry.date.addingTimeInterval(-86400)))
    let tomorrow = entry.times(entry.day(entry.date.addingTimeInterval(86400)))
    let all = (yesterday + today + tomorrow).sorted { $0.at < $1.at }
    let prev = all.last { $0.at <= entry.date }
    let next = all.first { $0.at > entry.date && $0.key != "sunrise" }
    // The night: Maghrib to Fajr (yesterday's Maghrib before today's Fajr).
    let fajrToday = today.first { $0.key == "fajr" }?.at
    let night: (Date, Date)? = {
      if let f = fajrToday, entry.date < f, let m = yesterday.first(where: { $0.key == "maghrib" })?.at { return (m, f) }
      if let m = today.first(where: { $0.key == "maghrib" })?.at, let f = tomorrow.first(where: { $0.key == "fajr" })?.at {
        return (m, f)
      }
      return nil
    }()
    RattilFrame(entry) {
      if today.isEmpty {
        noData(entry)
      } else {
        HStack(spacing: 12) {
          VStack(spacing: 8) {
            VStack(spacing: 1) {
              Text(dateText(entry.date, "EEEE", arabic: entry.arabic)).font(.system(size: 13, weight: .semibold))
                .foregroundColor(style.gold)
              Text(entry.d(String(day?.hn ?? 0))).font(.system(size: 36, weight: .bold))
              Text(entry.d("\(day?.hm ?? "") \(day?.hy ?? 0)")).font(.system(size: 11))
              Text(dateText(entry.date, "d MMMM yyyy", arabic: entry.arabic)).font(.system(size: 11))
                .foregroundColor(muted(entry.palette))
            }
            .padding(6).frame(maxWidth: .infinity, maxHeight: .infinity).modifier(Pill(gold: nil))
            VStack(spacing: 1) {
              Text(entry.t("فاتت", "Passed")).font(.system(size: 10)).foregroundColor(muted(entry.palette))
              Text(prev?.name ?? "").font(.system(size: 14, weight: .semibold))
              if let p = prev {
                Text(p.at, style: .timer).font(.system(size: 13).monospacedDigit()).foregroundColor(muted(entry.palette))
                  .multilineTextAlignment(.center)
              }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity).modifier(Pill(gold: nil))
            VStack(spacing: 1) {
              Text(entry.t("القادمة", "Next")).font(.system(size: 10)).foregroundColor(style.gold)
              Text(next?.name ?? "").font(.system(size: 15, weight: .semibold))
              if let n = next {
                Text(n.at, style: .timer).font(.system(size: 18, weight: .bold).monospacedDigit()).foregroundColor(style.gold)
                  .multilineTextAlignment(.center)
              }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity).modifier(Pill(gold: style.gold))
          }
          .lineLimit(1).minimumScaleFactor(0.6)
          .frame(width: 124)
          VStack(spacing: 0) {
            ForEach(Array(today.enumerated()), id: \.offset) { _, t in
              let on = next.map { $0.key == t.key && abs($0.at.timeIntervalSince(t.at)) < 1 } == true
              HStack {
                Text(t.name)
                Spacer(minLength: 4)
                Text(entry.clockText(t.at))
              }
              .font(.system(size: 14, weight: on ? .bold : .regular))
              .foregroundColor(on ? style.gold : (t.key == "sunrise" ? muted(entry.palette) : ink))
              .padding(.horizontal, 6)
              .frame(maxHeight: .infinity)
              .background(RoundedRectangle(cornerRadius: 9).fill(on ? Color.white.opacity(0.09) : .clear))
            }
            Rectangle().fill(style.gold.opacity(0.35)).frame(height: 1).padding(.vertical, 4)
            if let n = night {
              let m = n.0
              let f = n.1
              let len = f.timeIntervalSince(m)
              Group {
                HStack {
                  Text(entry.t("منتصف الليل", "Midnight"))
                  Spacer()
                  Text(entry.clockText(m.addingTimeInterval(len / 2)))
                }
                .frame(maxHeight: .infinity)
                HStack {
                  Text(entry.t("الثلث الأخير", "Last third"))
                  Spacer()
                  Text(entry.clockText(f.addingTimeInterval(-len / 3)))
                }
                .frame(maxHeight: .infinity)
              }
              .font(.system(size: 12)).foregroundColor(muted(entry.palette)).padding(.horizontal, 6)
            }
          }
          .lineLimit(1).minimumScaleFactor(0.7)
        }
      }
    }
    .widgetURL(widgetLink("prayer"))
  }
}

private func rattilWidget<V: View>(
  _ kind: String, _ name: String, _ about: String, _ families: [WidgetFamily], @ViewBuilder view: @escaping (RattilEntry) -> V
) -> some WidgetConfiguration {
  StaticConfiguration(kind: kind, provider: RattilProvider()) { entry in view(entry) }
    .configurationDisplayName(name)
    .description(about)
    .supportedFamilies(families)
}

struct HijriDateWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("HijriDateWidget", "التاريخ الهجري", "اليوم والشهر والسنة الهجرية · Hijri date", [.systemSmall]) {
      HijriDateView(entry: $0)
    }
  }
}

struct AyahWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("AyahWidget", "آية", "آية بخط المصحف تتغير كل ساعة · An ayah every hour", [.systemSmall, .systemMedium]) {
      AyahView(entry: $0)
    }
  }
}

struct DhikrWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("DhikrWidget", "ذِكر", "ذِكر من أذكار التطبيق · A dhikr every hour", [.systemSmall, .systemMedium]) {
      DhikrView(entry: $0)
    }
  }
}

struct MushafWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("MushafWidget", "المصحف والختمة", "آخر صفحة وتقدّم الختمة · Last page and khatma", [.systemSmall, .systemMedium]) {
      MushafView(entry: $0)
    }
  }
}

struct SeasonsWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("SeasonsWidget", "رمضان والعيد", "الأيام الباقية على رمضان والعيدين · Days to Ramadan and Eid", [.systemSmall, .systemMedium]) {
      SeasonsView(entry: $0)
    }
  }
}

struct TimeDhikrWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("TimeDhikrWidget", "ذِكر الوقت", "أذكار الصباح والمساء والنوم في وقتها · Adhkar of the time", [.systemSmall, .systemMedium]) {
      TimeDhikrView(entry: $0)
    }
  }
}

struct AllTimesWidget: Widget {
  var body: some WidgetConfiguration {
    rattilWidget("AllTimesWidget", "المواقيت كاملة", "كل المواقيت ومنتصف الليل والثلث الأخير · All times", [.systemLarge]) {
      AllTimesView(entry: $0)
    }
  }
}

@main
struct RattilWidgets: WidgetBundle {
  var body: some Widget {
    PrayerWidget()
    HijriDateWidget()
    AyahWidget()
    DhikrWidget()
    MushafWidget()
    SeasonsWidget()
    TimeDhikrWidget()
    AllTimesWidget()
  }
}
