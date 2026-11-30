import AVFoundation
import AppIntents
import CoreLocation
import Flutter
import MediaPlayer
import UIKit
import UserNotifications
#if canImport(AlarmKit)
import ActivityKit
import AlarmKit
import AppIntents
import SwiftUI
#endif

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var heading: HeadingStreamHandler?

  /// One Flutter engine for the phone screen and CarPlay. CarPlay can start the app with the
  /// phone locked and no phone screen at all, so the engine runs on its own (headless) and the
  /// phone screen, when it opens, shows the same engine (SceneDelegate). Driving mode then keeps
  /// playing and counting whichever screen started it.
  lazy var engine: FlutterEngine = {
    let engine = FlutterEngine(name: "rattil", project: nil, allowHeadlessExecution: true)
    engine.run()
    GeneratedPluginRegistrant.register(with: engine)
    // Qibla compass heading channel (HeadingStreamHandler below).
    if let registrar = engine.registrar(forPlugin: "RattilHeading") {
      heading = HeadingStreamHandler.register(with: registrar.messenger())
    }
    // CarPlay list (CarPlaySceneDelegate.swift).
    CarPlayChannel.shared.attach(engine.binaryMessenger)
    // Full adhan on iPhone: the recording cut into notification sounds, and iOS 26 alarms (AdhanNative below).
    AdhanNative.attach(engine.binaryMessenger)
    // «دعاء الركوب» (Shortcuts) and the traveller's notice (CarDuaNative, TravelMonitor below).
    CarDuaNative.attach(engine.binaryMessenger)
    TravelMonitor.shared.attach(engine.binaryMessenger)
    return engine
  }()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets adhan notifications (flutter_local_notifications) show while the app is in the foreground.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    // The traveller's notice: iOS starts the app in the background when the phone leaves home's region,
    // so the monitor must be ready at every launch.
    TravelMonitor.shared.start()
    TravelMonitor.shared.registerAsk()
    _ = engine
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// «هل أنت مسافر؟» answers are handled here (TravelMonitor.handleAsk); every other tap goes to the
  /// notifications plugin as before.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if TravelMonitor.shared.handleAsk(response) {
      completionHandler()
      return
    }
    super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
  }
}


/// Qibla compass: streams the iPhone's heading (degrees clockwise from MAGNETIC north) from
/// CLLocationManager, which is calibrated and fused by iOS. Magnetic heading needs no location
/// permission; the Dart side adds the magnetic declination (WMM2025) to get true north.
final class HeadingStreamHandler: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  static func register(with messenger: FlutterBinaryMessenger) -> HeadingStreamHandler {
    let handler = HeadingStreamHandler()
    FlutterEventChannel(name: "org.rattil.app/heading", binaryMessenger: messenger).setStreamHandler(handler)
    return handler
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else {
      return FlutterError(code: "no_sensor", message: "Heading not available", details: nil)
    }
    sink = events
    manager.delegate = self
    manager.headingFilter = 1
    manager.headingOrientation = .portrait
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopUpdatingHeading()
    sink = nil
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
    // Negative accuracy means the reading is invalid (interference / not calibrated).
    if newHeading.headingAccuracy < 0 {
      sink?(["cal": 0])
      return
    }
    sink?(["acc": newHeading.headingAccuracy])
    sink?(newHeading.magneticHeading)
  }

  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool { true }
}


/// Full adhan on iPhone (lib/data/notifications.dart, AdhanRing). iOS plays at most 30 s of a notification
/// sound (a longer file plays the default sound instead), so the muezzin's recording is cut into parts of at
/// most 29 s, each ending at a pause between the adhan's phrases, and saved as Library/Sounds/
/// rattil_adhan_<voice>_<k>.caf; Dart rings them as notifications back to back. The whole recording is also
/// saved (rattil_adhan_<voice>_full.caf) for the iOS 26 alarm (AlarmKit), which rings it even on silent.
enum AdhanNative {
  static let channelName = "org.rattil.app/adhan"
  /// Raise when the cutting changes, so old parts are made again.
  static let version = 1
  static let maxPart = 29.0
  static let minPart = 15.0
  static let maxParts = 12
  private static let queue = DispatchQueue(label: "org.rattil.adhan.parts", qos: .utility)

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "prepareParts":
        guard let voice = args["voice"] as? String, let url = sourceURL(args) else {
          result([Int]())
          return
        }
        queue.async {
          let parts = (try? prepare(source: url, voice: voice)) ?? []
          DispatchQueue.main.async { result(parts) }
        }
      case "cancelAll":
        AdhanAlarms.cancelAll { result(nil) }
      case "alarmState":
        AdhanAlarms.state { result($0) }
      case "alarmRequest":
        AdhanAlarms.request { result($0) }
      case "alarmSchedule":
        AdhanAlarms.schedule(args) { result($0) }
      case "takeAlarmTap":
        let d = UserDefaults.standard
        let tap = d.string(forKey: AdhanAlarms.tapKey)
        d.removeObject(forKey: AdhanAlarms.tapKey)
        result(tap)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// A bundled Flutter asset ("asset") or a downloaded file ("path").
  private static func sourceURL(_ args: [String: Any]) -> URL? {
    if let asset = args["asset"] as? String {
      let key = FlutterDartProject.lookupKey(forAsset: asset)
      guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return nil }
      return URL(fileURLWithPath: path)
    }
    if let path = args["path"] as? String, FileManager.default.fileExists(atPath: path) {
      return URL(fileURLWithPath: path)
    }
    return nil
  }

  static var soundsDir: URL {
    FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("Sounds", isDirectory: true)
  }

  static func partURL(_ voice: String, _ k: Int) -> URL {
    soundsDir.appendingPathComponent("rattil_adhan_\(voice)_\(k).caf")
  }

  static func fullURL(_ voice: String) -> URL {
    soundsDir.appendingPathComponent("rattil_adhan_\(voice)_full.caf")
  }

  /// Cuts [source] into parts (once; a small JSON next to them remembers the lengths) and returns the
  /// length of each part in whole seconds.
  static func prepare(source: URL, voice: String) throws -> [Int] {
    let fm = FileManager.default
    try fm.createDirectory(at: soundsDir, withIntermediateDirectories: true)
    let manifest = soundsDir.appendingPathComponent("rattil_adhan_\(voice).json")
    let size = ((try? fm.attributesOfItem(atPath: source.path))?[.size] as? NSNumber)?.intValue ?? 0
    if let data = try? Data(contentsOf: manifest),
       let m = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
       m["v"] as? Int == version, m["size"] as? Int == size,
       let parts = m["parts"] as? [Int], !parts.isEmpty,
       parts.indices.allSatisfy({ fm.fileExists(atPath: partURL(voice, $0).path) }),
       fm.fileExists(atPath: fullURL(voice).path) {
      return parts
    }

    // Decode to mono floats (about 22 kHz is plenty for a voice and keeps the files small).
    let input = try AVAudioFile(forReading: source)
    let fmt = input.processingFormat
    let channels = Int(fmt.channelCount)
    let step = fmt.sampleRate >= 32000 ? 2 : 1
    let rate = fmt.sampleRate / Double(step)
    var mono = [Float]()
    mono.reserveCapacity(Int(input.length) / step + 1)
    let chunk: AVAudioFrameCount = 1 << 16
    guard let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: chunk) else { return [] }
    var carry: Float = 0
    var carried = 0
    while input.framePosition < input.length {
      try input.read(into: buf, frameCount: chunk)
      let n = Int(buf.frameLength)
      if n == 0 { break }
      guard let data = buf.floatChannelData else { return [] }
      for i in 0..<n {
        var v: Float = 0
        for c in 0..<channels { v += data[c][i] }
        carry += v / Float(channels)
        carried += 1
        if carried == step {
          mono.append(carry / Float(step))
          carry = 0
          carried = 0
        }
      }
    }
    if mono.isEmpty { return [] }

    // Loudness of every 50 ms, to cut where the muezzin pauses.
    let win = max(1, Int(rate * 0.05))
    var energy = [Float]()
    var i = 0
    while i < mono.count {
      let end = min(mono.count, i + win)
      var e: Float = 0
      for j in i..<end { e += mono[j] * mono[j] }
      energy.append(e / Float(end - i))
      i = end
    }
    func quiet(at second: Double) -> Float {
      // Mean loudness of the half second around [second].
      let c = Int(second / 0.05)
      let lo = max(0, c - 5), hi = min(energy.count - 1, c + 5)
      if lo > hi { return 0 }
      var e: Float = 0
      for k in lo...hi { e += energy[k] }
      return e / Float(hi - lo + 1)
    }

    let total = Double(mono.count) / rate
    var cuts = [Int]()  // whole seconds where each part starts
    var start = 0
    while true {
      cuts.append(start)
      let left = total - Double(start)
      if left <= maxPart || cuts.count == maxParts { break }
      var best = start + Int(maxPart)
      var bestE = Float.greatestFiniteMagnitude
      var s = start + Int(minPart)
      while s <= start + Int(maxPart) {
        let e = quiet(at: Double(s))
        if e < bestE {
          bestE = e
          best = s
        }
        s += 1
      }
      start = best
    }

    let settings: [String: Any] = [
      AVFormatIDKey: kAudioFormatAppleIMA4,
      AVSampleRateKey: rate,
      AVNumberOfChannelsKey: 1,
    ]
    func write(_ url: URL, from: Int, to: Int) throws {
      try? fm.removeItem(at: url)
      guard let outFmt = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1),
            let out = AVAudioPCMBuffer(pcmFormat: outFmt, frameCapacity: AVAudioFrameCount(max(1, to - from))),
            let dst = out.floatChannelData?[0] else { return }
      let n = to - from
      let fade = min(n / 2, Int(rate * 0.04))
      for j in 0..<n {
        var v = mono[from + j]
        if j < fade { v *= Float(j) / Float(fade) }
        if j >= n - fade { v *= Float(n - 1 - j) / Float(fade) }
        dst[j] = v
      }
      out.frameLength = AVAudioFrameCount(n)
      let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: .pcmFormatFloat32, interleaved: false)
      try file.write(from: out)
    }

    var parts = [Int]()
    for (k, c) in cuts.enumerated() {
      let from = Int(Double(c) * rate)
      let isLast = k == cuts.count - 1
      let endSec = isLast ? min(total, Double(c) + maxPart) : Double(cuts[k + 1])
      let to = min(mono.count, Int(endSec * rate))
      if to <= from { break }
      try write(partURL(voice, k), from: from, to: to)
      parts.append(isLast ? Int(ceil(endSec - Double(c))) : cuts[k + 1] - c)
    }
    try write(fullURL(voice), from: 0, to: mono.count)
    let info: [String: Any] = ["v": version, "size": size, "parts": parts]
    if let data = try? JSONSerialization.data(withJSONObject: info) { try? data.write(to: manifest) }
    return parts
  }
}

/// iOS 26+ (AlarmKit): the adhan rings as a system alarm with the whole recording, even on silent, with a
/// stop button and a button that opens the app to continue the adhan there. Older iOS answers "unavailable".
enum AdhanAlarms {
  static let tapKey = "rattil.adhanAlarmTap"
  static let idsKey = "rattil.adhanAlarmIds"
  static let payloadsKey = "rattil.adhanAlarmPayloads"

  static func uuid(_ id: Int) -> UUID {
    UUID(uuidString: String(format: "52415454-494c-4144-4841-%012ld", id % 1_000_000_000_000)) ?? UUID()
  }

  static func state(_ done: @escaping (String) -> Void) {
    #if canImport(AlarmKit)
    if #available(iOS 26.0, *) {
      Task { @MainActor in
        let st = await AlarmManager.shared.authorizationState
        done(st == .authorized ? "authorized" : st == .notDetermined ? "notDetermined" : "denied")
      }
      return
    }
    #endif
    done("unavailable")
  }

  static func request(_ done: @escaping (String) -> Void) {
    #if canImport(AlarmKit)
    if #available(iOS 26.0, *) {
      Task { @MainActor in
        do {
          let st = try await AlarmManager.shared.requestAuthorization()
          done(st == .authorized ? "authorized" : st == .notDetermined ? "notDetermined" : "denied")
        } catch {
          done("denied")
        }
      }
      return
    }
    #endif
    done("unavailable")
  }

  static func cancelAll(_ done: @escaping () -> Void) {
    let d = UserDefaults.standard
    let ids = d.array(forKey: idsKey) as? [String] ?? []
    d.removeObject(forKey: idsKey)
    d.removeObject(forKey: payloadsKey)
    #if canImport(AlarmKit)
    if #available(iOS 26.0, *), !ids.isEmpty {
      Task { @MainActor in
        for s in ids {
          if let id = UUID(uuidString: s) { try? await AlarmManager.shared.cancel(id: id) }
        }
        done()
      }
      return
    }
    #endif
    done()
  }

  static func schedule(_ args: [String: Any], _ done: @escaping (Any?) -> Void) {
    #if canImport(AlarmKit)
    if #available(iOS 26.0, *) {
      guard let id = args["id"] as? Int, let at = args["atMillis"] as? NSNumber else {
        done(FlutterError(code: "args", message: "id/atMillis missing", details: nil))
        return
      }
      let title = args["title"] as? String ?? ""
      let sound = args["sound"] as? String ?? ""
      let stopLabel = args["stopLabel"] as? String ?? "Stop"
      let openLabel = args["openLabel"] as? String ?? "Open"
      let payload = args["payload"] as? String ?? ""
      let alarmId = uuid(id)
      let date = Date(timeIntervalSince1970: at.doubleValue / 1000)
      Task { @MainActor in
        do {
          let stop = AlarmButton(text: LocalizedStringResource(stringLiteral: stopLabel), textColor: .white, systemImageName: "stop.fill")
          let open = AlarmButton(text: LocalizedStringResource(stringLiteral: openLabel), textColor: .white, systemImageName: "speaker.wave.2.fill")
          let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: title),
            stopButton: stop,
            secondaryButton: open,
            secondaryButtonBehavior: .custom
          )
          let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: AdhanAlarmMetadata(),
            tintColor: Color(red: 0.55, green: 0.4, blue: 0.2)
          )
          let config = AlarmManager.AlarmConfiguration(
            countdownDuration: nil,
            schedule: .fixed(date),
            attributes: attributes,
            secondaryIntent: ContinueAdhanIntent(alarmId: alarmId.uuidString),
            sound: sound.isEmpty ? .default : .named(sound)
          )
          _ = try await AlarmManager.shared.schedule(id: alarmId, configuration: config)
          let d = UserDefaults.standard
          var ids = d.array(forKey: idsKey) as? [String] ?? []
          ids.append(alarmId.uuidString)
          d.set(ids, forKey: idsKey)
          var payloads = d.dictionary(forKey: payloadsKey) as? [String: String] ?? [:]
          payloads[alarmId.uuidString] = payload
          d.set(payloads, forKey: payloadsKey)
          done(nil)
        } catch {
          done(FlutterError(code: "alarm", message: "\(error)", details: nil))
        }
      }
      return
    }
    #endif
    done(FlutterError(code: "unavailable", message: "AlarmKit needs iOS 26", details: nil))
  }

}

#if canImport(AlarmKit)
@available(iOS 26.0, *)
struct AdhanAlarmMetadata: AlarmMetadata {
  init() {}
}

/// The alarm's "continue in app" button: opens the app, which plays the rest of the adhan
/// (Dart asks for the tap with "takeAlarmTap").
@available(iOS 26.0, *)
struct ContinueAdhanIntent: LiveActivityIntent {
  static let title: LocalizedStringResource = "Continue the adhan"
  static let openAppWhenRun: Bool = true

  @Parameter(title: "Alarm")
  var alarmId: String

  init() {}

  init(alarmId: String) {
    self.alarmId = alarmId
  }

  func perform() async throws -> some IntentResult {
    let d = UserDefaults.standard
    let payloads = d.dictionary(forKey: AdhanAlarms.payloadsKey) as? [String: String] ?? [:]
    if let p = payloads[alarmId] { d.set(p, forKey: AdhanAlarms.tapKey) }
    return .result()
  }
}
#endif


// MARK: - «دعاء الركوب» and the traveller's notice (owner 2026-11-29, off until the user turns them on)

/// The flutter_local_notifications format, so a tap on a notice posted here reaches Dart
/// (lib/data/notifications.dart routeTaps) like the plugin's own notifications.
enum RattilNotice {
  static func post(id: Int, title: String, body: String, route: String, sound: Bool = true) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    if sound { content.sound = .default }
    content.userInfo = [
      "NotificationId": id,
      "presentAlert": true,
      "presentSound": true,
      "presentBadge": false,
      "presentBanner": true,
      "presentList": true,
      "payload": "route|\(route)",
    ]
    let req = UNNotificationRequest(identifier: String(id), content: content, trigger: nil)
    UNUserNotificationCenter.current().add(req)
  }
}

/// «دعاء الركوب» on iPhone. iOS does not tell an app that the car connected while it is closed, so the user
/// adds a Shortcuts automation («when CarPlay / the car's Bluetooth connects» → «دعاء الركوب»), which runs
/// [RideDuaIntent]; CarPlay opening the app plays it too (Dart). The settings come from Dart ("config").
enum CarDuaNative {
  static let channelName = "org.rattil.app/car_dua"
  static let configKey = "rattil.carDua.config"
  static let lastKey = "rattil.carDua.last"
  static var player: AVAudioPlayer?
  private static let delegate = Finish()

  static func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "config":
        var c = args
        c.removeValue(forKey: "devices")
        UserDefaults.standard.set(c, forKey: configKey)
        result(nil)
      case "takeTurn":
        result(takeTurn(gapMinutes: args["gapMinutes"] as? Int ?? 30))
      case "paired":
        result(nil)
      case "openShortcuts":
        guard let url = URL(string: "shortcuts://") else {
          result(false)
          return
        }
        UIApplication.shared.open(url) { result($0) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static var config: [String: Any] { UserDefaults.standard.dictionary(forKey: configKey) ?? [:] }

  /// True (and remembered) when the dua may play now: once per ride, shared by CarPlay and the shortcut.
  static func takeTurn(gapMinutes: Int) -> Bool {
    let d = UserDefaults.standard
    let now = Date().timeIntervalSince1970
    if now - d.double(forKey: lastKey) < Double(gapMinutes * 60) { return false }
    d.set(now, forKey: lastKey)
    return true
  }

  /// Plays the bundled recording (when on and due). [force]: the user ran the shortcut by hand.
  @discardableResult
  static func play(force: Bool) -> Bool {
    let c = config
    if !force && (c["enabled"] as? Bool ?? false) == false { return false }
    if !force && !takeTurn(gapMinutes: c["gapMinutes"] as? Int ?? 30) { return false }
    return play(
      asset: c["asset"] as? String ?? "assets/audio/travel/206.mp3",
      title: c["title"] as? String ?? "دعاء الركوب")
  }

  /// Plays one bundled dua with the lock screen / CarPlay «Now Playing» card, whose pause button stops it
  /// (owner 2026-11-30: the riding dua plays by itself and the user can stop it).
  @discardableResult
  static func play(asset: String, title: String) -> Bool {
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return false }
    do {
      stop()
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
      try session.setActive(true)
      let p = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
      p.delegate = delegate
      player = p
      let ok = p.play()
      if ok { showNowPlaying(title: title, duration: p.duration) }
      return ok
    } catch {
      return false
    }
  }

  /// Stops the dua (the «Now Playing» pause / stop button, or a new dua).
  static func stop() {
    guard let p = player else { return }
    p.stop()
    player = nil
    clearNowPlaying()
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }

  private static var commandTargets: [(MPRemoteCommand, Any)] = []

  private static func showNowPlaying(title: String, duration: TimeInterval) {
    MPNowPlayingInfoCenter.default().nowPlayingInfo = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: "رتّل وصلِّ",
      MPMediaItemPropertyPlaybackDuration: duration,
      MPNowPlayingInfoPropertyElapsedPlaybackTime: 0,
      MPNowPlayingInfoPropertyPlaybackRate: 1.0,
    ]
    let center = MPRemoteCommandCenter.shared()
    for command in [center.pauseCommand, center.stopCommand, center.togglePlayPauseCommand] as [MPRemoteCommand] {
      command.isEnabled = true
      let target = command.addTarget { _ in
        guard CarDuaNative.player != nil else { return .noActionableNowPlayingItem }
        CarDuaNative.stop()
        return .success
      }
      commandTargets.append((command, target))
    }
  }

  private static func clearNowPlaying() {
    if commandTargets.isEmpty { return }
    for (command, target) in commandTargets { command.removeTarget(target) }
    commandTargets = []
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
  }

  private final class Finish: NSObject, AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
      if CarDuaNative.player === player { CarDuaNative.stop() }
    }
  }
}

/// The action the Shortcuts automation runs. Plays in the background, without opening the app.
@available(iOS 17.0, *)
struct RideDuaIntent: AudioPlaybackIntent {
  static let title: LocalizedStringResource = "دعاء الركوب"
  static let openAppWhenRun: Bool = false

  init() {}

  func perform() async throws -> some IntentResult {
    await MainActor.run { _ = CarDuaNative.play(force: false) }
    return .result()
  }
}

@available(iOS 17.0, *)
struct RattilShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: RideDuaIntent(),
      phrases: ["دعاء الركوب في \(.applicationName)", "Riding dua in \(.applicationName)"],
      shortTitle: "دعاء الركوب",
      systemImageName: "car.fill"
    )
  }
}

/// The traveller's notice on iPhone: two circles around home watched by iOS (region monitoring, no GPS
/// tracking, needs location «Always»). Leaving the [limitKm] circle posts the notice once per trip; coming
/// back inside the [resetKm] circle lets the next trip notify again. Same rule as lib/domain/travel.dart.
/// Nothing leaves the phone; only whether this trip was notified is kept.
///
/// «هل أنت مسافر؟» (owner 2026-11-30, its own switch): iOS watches at most 20 circles, so the phone's significant
/// moves (cell-tower level) pick the nearest airports (airports.v1.json, OurAirports) and, with the precise
/// position, the nearest bus/microbus stations and ports (stations.v1.json, OpenStreetMap) to watch. Entering one
/// asks «هل أنت مسافر؟» once per place a day; «نعم» plays the travel dua and shows its text, «لا» keeps quiet for
/// a few hours.
final class TravelMonitor: NSObject, CLLocationManagerDelegate {
  static let shared = TravelMonitor()
  static let channelName = "org.rattil.app/travel"
  static let configKey = "rattil.travel.config"
  static let notifiedKey = "rattil.travel.notified"
  static let noticeId = 7_200_001
  private static let far = "rattil.travel.far"
  private static let near = "rattil.travel.near"
  private static let airportPrefix = "rattil.airport."
  static let airportNoticeId = 7_200_002
  static let airportLastKey = "rattil.airport.last"
  static let airportAtKey = "rattil.airport.at"
  static let quietKey = "rattil.airport.quietUntil"
  private static let airportGap: TimeInterval = 24 * 60 * 60
  private static let quietAfterNo: TimeInterval = 6 * 60 * 60
  /// iOS watches at most 20 circles: 2 for home, then the nearest airports and the nearest stations/ports.
  private static let airportRegions = 4
  private static let stationRegions = 12
  static let askCategory = "rattil.travelAsk"
  static let askYes = "rattil.travelAsk.yes"
  static let askNo = "rattil.travelAsk.no"
  /// Airports [iata, lat, lng, radius km] and stations/ports [osm id, lat, lng, radius km, "b"|"p"].
  private lazy var places: [Place] = loadPlaces()

  struct Place {
    let id: String
    let lat: Double
    let lng: Double
    let km: Double
    /// "a" airport, "b" bus/microbus station, "p" port
    let kind: String
  }

  private let manager = CLLocationManager()
  private var started = false

  func start() {
    if started { return }
    started = true
    manager.delegate = self
    apply()
  }

  func attach(_ messenger: FlutterBinaryMessenger) {
    start()
    let channel = FlutterMethodChannel(name: TravelMonitor.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "config":
        let d = UserDefaults.standard
        let before = d.dictionary(forKey: TravelMonitor.configKey) ?? [:]
        d.set(args, forKey: TravelMonitor.configKey)
        let moved = (before["lat"] as? Double) != (args["lat"] as? Double) ||
          (before["lng"] as? Double) != (args["lng"] as? Double)
        if moved || (args["enabled"] as? Bool ?? false) == false { d.set(false, forKey: TravelMonitor.notifiedKey) }
        self?.apply()
        result(nil)
      case "position":
        if let lat = args["lat"] as? Double, let lng = args["lng"] as? Double { self?.onPosition(lat, lng) }
        self?.apply()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private var config: [String: Any] { UserDefaults.standard.dictionary(forKey: TravelMonitor.configKey) ?? [:] }

  /// Starts or stops watching the circles to match the setting.
  func apply() {
    for r in manager.monitoredRegions where r.identifier.hasPrefix("rattil.travel") {
      manager.stopMonitoring(for: r)
    }
    applyAirports()
    let c = config
    guard (c["enabled"] as? Bool ?? false),
          let lat = c["lat"] as? Double, let lng = c["lng"] as? Double,
          manager.authorizationStatus == .authorizedAlways,
          CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else { return }
    let center = CLLocationCoordinate2D(latitude: lat, longitude: lng)
    let maxR = manager.maximumRegionMonitoringDistance
    let limit = Double(c["limitKm"] as? Int ?? 80) * 1000
    let reset = Double(c["resetKm"] as? Int ?? 25) * 1000
    let farRegion = CLCircularRegion(center: center, radius: min(limit, maxR), identifier: TravelMonitor.far)
    farRegion.notifyOnEntry = false
    farRegion.notifyOnExit = true
    let nearRegion = CLCircularRegion(center: center, radius: min(reset, maxR), identifier: TravelMonitor.near)
    nearRegion.notifyOnEntry = true
    nearRegion.notifyOnExit = false
    manager.startMonitoring(for: farRegion)
    manager.startMonitoring(for: nearRegion)
  }

  // MARK: airports

  private func loadList(_ asset: String, _ field: String) -> [[Any]] {
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard let path = Bundle.main.path(forResource: key, ofType: nil),
          let data = FileManager.default.contents(atPath: path),
          let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let list = json[field] as? [[Any]] else { return [] }
    return list
  }

  private func loadPlaces() -> [Place] {
    let c = config
    let airports = loadList(c["airportAsset"] as? String ?? "assets/content/airports.v1.json", "airports")
    let stations = loadList(c["stationsAsset"] as? String ?? "assets/content/stations.v1.json", "stations")
    return (airports + stations).compactMap { a in
      guard a.count >= 4, let id = a[0] as? String, let lat = (a[1] as? NSNumber)?.doubleValue,
            let lng = (a[2] as? NSNumber)?.doubleValue, let km = (a[3] as? NSNumber)?.doubleValue else { return nil }
      return Place(id: id, lat: lat, lng: lng, km: km, kind: a.count >= 5 ? (a[4] as? String ?? "b") : "a")
    }
  }

  /// A station or port is a few hundred metres across: it needs the precise position.
  private var precise: Bool { manager.accuracyAuthorization == .fullAccuracy }

  private var airportOn: Bool {
    (config["airport"] as? Bool ?? false) && manager.authorizationStatus == .authorizedAlways
  }

  /// Watches the airports near the phone (and its significant moves) while the switch is on.
  private func applyAirports() {
    if !airportOn {
      for r in manager.monitoredRegions where r.identifier.hasPrefix(TravelMonitor.airportPrefix) {
        manager.stopMonitoring(for: r)
      }
      manager.stopMonitoringSignificantLocationChanges()
      return
    }
    if CLLocationManager.significantLocationChangeMonitoringAvailable() {
      manager.startMonitoringSignificantLocationChanges()
    }
    if let loc = manager.location { watchAirports(near: loc) }
  }

  private func watchAirports(near loc: CLLocation) {
    guard airportOn, CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else { return }
    let near = places
      .filter { abs($0.lat - loc.coordinate.latitude) < 3 && abs($0.lng - loc.coordinate.longitude) < 3 }
      .map { a in (a, CLLocation(latitude: a.lat, longitude: a.lng).distance(from: loc)) }
      .filter { $0.1 < 300_000 }
      .sorted { $0.1 < $1.1 }
    let airports = near.filter { $0.0.kind == "a" }.prefix(TravelMonitor.airportRegions)
    let stations = precise ? Array(near.filter { $0.0.kind != "a" }.prefix(TravelMonitor.stationRegions)) : []
    let nearest = Array(airports) + stations
    let wanted = Set(nearest.map { TravelMonitor.airportPrefix + $0.0.id })
    for r in manager.monitoredRegions where r.identifier.hasPrefix(TravelMonitor.airportPrefix) && !wanted.contains(r.identifier) {
      manager.stopMonitoring(for: r)
    }
    let have = Set(manager.monitoredRegions.map { $0.identifier })
    for (a, _) in nearest where !have.contains(TravelMonitor.airportPrefix + a.id) {
      let r = CLCircularRegion(
        center: CLLocationCoordinate2D(latitude: a.lat, longitude: a.lng),
        radius: a.km * 1000,
        identifier: TravelMonitor.airportPrefix + a.id)
      r.notifyOnEntry = true
      r.notifyOnExit = false
      manager.startMonitoring(for: r)
    }
    checkAirport(loc.coordinate.latitude, loc.coordinate.longitude, accuracy: loc.horizontalAccuracy)
  }

  /// Already inside a place's circle (same rule as lib/domain/travel.dart placeAt).
  private func checkAirport(_ lat: Double, _ lng: Double, accuracy: Double = 0) {
    guard airportOn, accuracy <= 3000 else { return }
    let here = CLLocation(latitude: lat, longitude: lng)
    for a in places where abs(a.lat - lat) <= 0.2 && abs(a.lng - lng) <= 0.3 {
      if a.kind != "a" && (accuracy > 300 || !precise) { continue }
      if CLLocation(latitude: a.lat, longitude: a.lng).distance(from: here) <= a.km * 1000 {
        ask(a)
        return
      }
    }
  }

  /// «هل أنت مسافر؟» once per place a day, and not again for a few hours after «لا».
  private func ask(_ place: Place) {
    let d = UserDefaults.standard
    let now = Date().timeIntervalSince1970
    if now < d.double(forKey: TravelMonitor.quietKey) { return }
    if d.string(forKey: TravelMonitor.airportLastKey) == place.id &&
      now - d.double(forKey: TravelMonitor.airportAtKey) < TravelMonitor.airportGap { return }
    d.set(place.id, forKey: TravelMonitor.airportLastKey)
    d.set(now, forKey: TravelMonitor.airportAtKey)
    let c = config
    let whereName: String
    switch place.kind {
    case "b": whereName = c["placeStation"] as? String ?? ""
    case "p": whereName = c["placePort"] as? String ?? ""
    default: whereName = c["placeAirport"] as? String ?? ""
    }
    let body = (c["askBody"] as? String ?? "").replacingOccurrences(of: "{place}", with: whereName)
    registerAsk {
      let content = UNMutableNotificationContent()
      content.title = c["airportTitle"] as? String ?? ""
      content.body = body
      content.sound = .default
      content.categoryIdentifier = TravelMonitor.askCategory
      let req = UNNotificationRequest(identifier: String(TravelMonitor.airportNoticeId), content: content, trigger: nil)
      UNUserNotificationCenter.current().add(req)
    }
  }

  /// The «نعم» / «لا» buttons (kept beside any other category the app has).
  func registerAsk(_ then: @escaping () -> Void = {}) {
    let c = config
    let yes = UNNotificationAction(identifier: TravelMonitor.askYes, title: c["yes"] as? String ?? "نعم", options: [.foreground])
    let no = UNNotificationAction(identifier: TravelMonitor.askNo, title: c["no"] as? String ?? "لا", options: [])
    let cat = UNNotificationCategory(identifier: TravelMonitor.askCategory, actions: [yes, no], intentIdentifiers: [], options: [])
    let center = UNUserNotificationCenter.current()
    center.getNotificationCategories { have in
      var all = have.filter { $0.identifier != TravelMonitor.askCategory }
      all.insert(cat)
      center.setNotificationCategories(all)
      DispatchQueue.main.async(execute: then)
    }
  }

  /// A tap on «هل أنت مسافر؟»: true when it was ours. «نعم» (or the notice itself) plays the travel dua and shows
  /// its text; «لا» keeps quiet for a few hours.
  func handleAsk(_ response: UNNotificationResponse) -> Bool {
    guard response.notification.request.content.categoryIdentifier == TravelMonitor.askCategory else { return false }
    if response.actionIdentifier == TravelMonitor.askNo || response.actionIdentifier == UNNotificationDismissActionIdentifier {
      if response.actionIdentifier == TravelMonitor.askNo {
        UserDefaults.standard.set(Date().timeIntervalSince1970 + TravelMonitor.quietAfterNo, forKey: TravelMonitor.quietKey)
      }
      return true
    }
    let c = config
    CarDuaNative.play(
      asset: c["travelAsset"] as? String ?? "assets/audio/travel/207.mp3",
      title: c["travelTitle"] as? String ?? "")
    RattilNotice.post(
      id: TravelMonitor.airportNoticeId + 10,
      title: c["travelTitle"] as? String ?? "",
      body: c["airportBody"] as? String ?? "",
      route: "dua:travel",
      sound: false)
    return true
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    if let loc = locations.last { watchAirports(near: loc) }
  }

  /// One position (the app is open): notice once per trip, and the travel dua at an airport.
  func onPosition(_ lat: Double, _ lng: Double) {
    checkAirport(lat, lng)
    let c = config
    guard (c["enabled"] as? Bool ?? false),
          let hLat = c["lat"] as? Double, let hLng = c["lng"] as? Double else { return }
    let km = CLLocation(latitude: hLat, longitude: hLng).distance(from: CLLocation(latitude: lat, longitude: lng)) / 1000
    step(km)
  }

  private func step(_ km: Double) {
    let c = config
    let d = UserDefaults.standard
    let notified = d.bool(forKey: TravelMonitor.notifiedKey)
    let limit = Double(c["limitKm"] as? Int ?? 80)
    let reset = Double(c["resetKm"] as? Int ?? 25)
    if !notified && km >= limit {
      d.set(true, forKey: TravelMonitor.notifiedKey)
      notify(km)
    } else if notified && km <= reset {
      d.set(false, forKey: TravelMonitor.notifiedKey)
    }
  }

  private func notify(_ km: Double) {
    let c = config
    var n = String(Int(km.rounded()))
    if c["arabicDigits"] as? Bool ?? true {
      let ar = Array("٠١٢٣٤٥٦٧٨٩")
      n = String(n.map { ch in ch.wholeNumberValue.map { ar[$0] } ?? ch })
    }
    let body = (c["body"] as? String ?? "").replacingOccurrences(of: "{km}", with: n)
    RattilNotice.post(id: TravelMonitor.noticeId, title: c["title"] as? String ?? "", body: body, route: "traveler")
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    guard region.identifier == TravelMonitor.far else { return }
    let c = config
    if let loc = manager.location, let lat = c["lat"] as? Double, let lng = c["lng"] as? Double {
      let km = CLLocation(latitude: lat, longitude: lng).distance(from: loc) / 1000
      step(max(km, Double(c["limitKm"] as? Int ?? 80)))
    } else {
      step(Double(c["limitKm"] as? Int ?? 80))
    }
  }

  func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
    if region.identifier.hasPrefix(TravelMonitor.airportPrefix) {
      let id = String(region.identifier.dropFirst(TravelMonitor.airportPrefix.count))
      if let p = places.first(where: { $0.id == id }) { ask(p) }
      return
    }
    guard region.identifier == TravelMonitor.near else { return }
    UserDefaults.standard.set(false, forKey: TravelMonitor.notifiedKey)
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    apply()
  }
}
