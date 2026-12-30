// The iPhone's own pieces for the Ultron HUD, the same commands as the Android plugins
// (VoicePlugin.kt, BrainPlugin.kt, CommandPlugin.kt). Pilot, Gemma and self-update have no
// iOS side: iOS lets no app tap other apps, and a sideloaded app updates by reinstalling.

import AVFoundation
import CoreImage
import Security
import Speech
import SwiftRs
import Tauri
import UIKit
import UserNotifications
import WebKit

private let pages: [String: String] = [
  "openrouter": "https://openrouter.ai/settings/keys",
  "nvidia": "https://build.nvidia.com/settings/api-keys",
  "google": "https://aistudio.google.com/apikey",
  "claude": "https://platform.claude.com/settings/keys",
  "openai": "https://platform.openai.com/api-keys",
  "star": "https://github.com/codeWithNitish01/OpenUltron",
  "problem": "https://github.com/codeWithNitish01/OpenUltron/issues/new",
  "releases": "https://github.com/codeWithNitish01/OpenUltron/releases",
  "privacy": "https://github.com/codeWithNitish01/OpenUltron#privacy",
  "credits": "https://github.com/codeWithNitish01/OpenUltron/blob/main/android/CREDITS.md",
  "instagram": "https://www.instagram.com/mrashwathama",
  "early": "https://github.com/codeWithNitish01/OpenUltron#early-access-for-supporters",
]

/** The key goes only to the address it was meant for. */
private final class NoRedirect: NSObject, URLSessionTaskDelegate {
  func urlSession(
    _ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void
  ) { completionHandler(nil) }
}

private func openPage(_ url: URL) {
  DispatchQueue.main.async { UIApplication.shared.open(url) }
}

// ------------------------------------------------------------------------------------ brain
struct CloudArgs: Decodable {
  let url: String
  let key: String
  let body: String
  let onData: Channel
}
struct PageArgs: Decodable { let page: String }
struct VaultArgs: Decodable { let data: String }

/**
 * cloud: a chat request to an AI service that refuses calls from web pages (no CORS), only the
 *   ones in clouds. Answers line by line. aistop cuts it off.
 * vaultget / vaultset: AI keys and the pairing key in the iOS Keychain, on this device only:
 *   never in an iCloud or computer backup, never moved to another phone.
 * open / paste: the key pages in Safari, and the key you copied there (iOS asks first).
 */
class BrainPlugin: Plugin {
  private let clouds: Set<String> = ["integrate.api.nvidia.com", "api.anthropic.com", "api.z.ai"]
  private var task: Task<Void, Never>?

  @objc public func cloud(_ invoke: Invoke) throws {
    let a = try invoke.parseArgs(CloudArgs.self)
    guard let url = URL(string: a.url), url.scheme == "https", let host = url.host, clouds.contains(host),
      url.path.hasSuffix("/chat/completions")
    else { return invoke.reject("Not an AI service Ultron knows") }
    var req = URLRequest(url: url, timeoutInterval: 30)
    req.httpMethod = "POST"
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    req.setValue("Bearer \(a.key)", forHTTPHeaderField: "Authorization")
    req.httpBody = Data(a.body.utf8)
    task = Task {
      do {
        let (bytes, res) = try await URLSession.shared.bytes(for: req, delegate: NoRedirect())
        let code = (res as? HTTPURLResponse)?.statusCode ?? 0
        if code != 200 { return invoke.reject("\(code)") }
        for try await line in bytes.lines where !line.isEmpty { a.onData.send(["text": line] as JsonObject) }
        a.onData.send(["end": true] as JsonObject)  // through the channel: the result may overtake the last words
        invoke.resolve()
      } catch {
        invoke.reject(String(describing: type(of: error)))  // never the message: it may hold the address
      }
    }
  }

  @objc public func aistop(_ invoke: Invoke) {
    task?.cancel()
    invoke.resolve()
  }

  @objc public func open(_ invoke: Invoke) throws {
    guard let page = pages[try invoke.parseArgs(PageArgs.self).page], let url = URL(string: page) else {
      return invoke.reject("Unknown page")
    }
    openPage(url)
    invoke.resolve()
  }

  @objc public func paste(_ invoke: Invoke) {
    DispatchQueue.main.async { invoke.resolve(["text": UIPasteboard.general.string ?? ""]) }
  }

  @objc public func saveqr(_ invoke: Invoke) {
    invoke.reject("Take a screenshot of the code instead, then open it in your UPI app.")
  }

  private let vault: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: "com.ultron.phone.vault",
    kSecAttrAccount as String: "vault",
  ]

  @objc public func vaultget(_ invoke: Invoke) {
    var q = vault
    q[kSecReturnData as String] = true
    var out: CFTypeRef?
    let found = SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess
    invoke.resolve(["data": found ? String(decoding: out as? Data ?? Data(), as: UTF8.self) : ""])
  }

  @objc public func vaultset(_ invoke: Invoke) throws {
    let data = try invoke.parseArgs(VaultArgs.self).data
    SecItemDelete(vault as CFDictionary)
    if data.isEmpty { return invoke.resolve() }
    var q = vault
    q[kSecValueData as String] = Data(data.utf8)
    q[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly  // no backup, no other phone
    let status = SecItemAdd(q as CFDictionary, nil)
    if status == errSecSuccess { invoke.resolve() } else { invoke.reject("Keychain \(status)") }
  }
}

// ------------------------------------------------------------------------------------ voice
struct ListenArgs: Decodable { var lang: String? }
struct SpeakArgs: Decodable {
  let text: String
  var lang: String?
  var male: Bool?
  var rate: Double?
}
struct QrArgs: Decodable {
  let gray: String  // base64, one brightness byte per pixel
  let width: Int
}

/**
 * listen: one sentence through Apple's speech recognizer (it ends after a short pause).
 * speak: the iPhone's own voice, resolved when the sentence ends. stop: cut both off.
 * qr: the text of a QR code in one camera picture (WKWebView has no BarcodeDetector).
 */
class VoicePlugin: Plugin, AVSpeechSynthesizerDelegate {
  private let engine = AVAudioEngine()
  private var recognition: SFSpeechRecognitionTask?
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var quiet: Timer?
  private let voice = AVSpeechSynthesizer()
  private var speaking: [ObjectIdentifier: Invoke] = [:]

  override init() {
    super.init()
    voice.delegate = self
  }

  @objc public func listen(_ invoke: Invoke) throws {
    let lang = try invoke.parseArgs(ListenArgs.self).lang ?? "en-US"
    SFSpeechRecognizer.requestAuthorization { ok in
      AVAudioApplication.requestRecordPermission { mic in
        DispatchQueue.main.async {
          guard ok == .authorized, mic else { return invoke.reject("Microphone permission denied") }
          guard let ears = SFSpeechRecognizer(locale: Locale(identifier: lang)), ears.isAvailable else {
            return invoke.reject("This iPhone has no speech recognizer for \(lang)")
          }
          self.hear(ears, invoke)
        }
      }
    }
  }

  private func hear(_ ears: SFSpeechRecognizer, _ invoke: Invoke) {
    stopListening()
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .duckOthers])  // .measurement made replies quiet
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      let req = SFSpeechAudioBufferRecognitionRequest()
      req.shouldReportPartialResults = true
      request = req
      let input = engine.inputNode
      input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0)) { buf, _ in req.append(buf) }
      engine.prepare()
      try engine.start()
      var answered = false
      let answer = { (text: String?) in
        if answered { return }
        answered = true
        self.stopListening()
        invoke.resolve(["text": text ?? ""])  // silence is '', as on Android: the HUD listens again
      }
      recognition = ears.recognitionTask(with: req) { result, error in
        DispatchQueue.main.async {
          if let r = result, r.isFinal { return answer(r.bestTranscription.formattedString) }
          if error != nil { return answer(result?.bestTranscription.formattedString) }
          // A short pause ends the sentence, as on Android.
          self.quiet?.invalidate()
          self.quiet = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { _ in req.endAudio() }
        }
      }
      quiet = Timer.scheduledTimer(withTimeInterval: 8, repeats: false) { _ in req.endAudio() }  // nothing said
    } catch {
      stopListening()
      invoke.reject("The microphone is busy")
    }
  }

  private func stopListening() {
    quiet?.invalidate()
    if engine.isRunning { engine.stop() }
    engine.inputNode.removeTap(onBus: 0)
    request?.endAudio()
    recognition?.cancel()
    recognition = nil
    request = nil
    loud()
  }

  /** Replies (ours, and the PC's voice in the web view) at full media volume on the speaker. */
  private func loud() {
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
    try? session.setActive(true)
  }

  @objc public func speak(_ invoke: Invoke) throws {
    let a = try invoke.parseArgs(SpeakArgs.self)
    let lang = a.lang ?? "en-US"
    let line = AVSpeechUtterance(string: a.text)
    let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == lang }
    line.voice = voices.first(where: { $0.gender == ((a.male ?? true) ? .male : .female) }) ?? voices.first
      ?? AVSpeechSynthesisVoice(language: lang)
    line.rate = Float(min(max(Double(AVSpeechUtteranceDefaultSpeechRate) * (a.rate ?? 1), 0.1), 1))
    DispatchQueue.main.async {
      self.loud()
      self.speaking[ObjectIdentifier(line)] = invoke
      self.voice.speak(line)
    }
  }

  func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish line: AVSpeechUtterance) { done(line) }
  func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel line: AVSpeechUtterance) { done(line) }
  private func done(_ line: AVSpeechUtterance) {
    DispatchQueue.main.async { self.speaking.removeValue(forKey: ObjectIdentifier(line))?.resolve() }
  }

  @objc public func stop(_ invoke: Invoke) {
    DispatchQueue.main.async {
      self.stopListening()
      self.voice.stopSpeaking(at: .immediate)
      invoke.resolve()
    }
  }

  @objc public func qr(_ invoke: Invoke) throws {
    let a = try invoke.parseArgs(QrArgs.self)
    guard let gray = Data(base64Encoded: a.gray), a.width > 0, gray.count % a.width == 0,
      let source = CGDataProvider(data: gray as CFData),
      let picture = CGImage(
        width: a.width, height: gray.count / a.width, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: a.width,
        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: 0), provider: source,
        decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    else { return invoke.reject("Not a picture") }
    let finder = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])
    let text = (finder?.features(in: CIImage(cgImage: picture)).first as? CIQRCodeFeature)?.messageString ?? ""
    invoke.resolve(["text": text])
  }
}

// --------------------------------------------------------------------------------- commands
struct CommandArgs: Decodable {
  let action: String
  var text: String?
  var number: Int?
  var hour: Int?
  var minute: Int?
}
struct LookupArgs: Decodable {
  let kind: String
  var query: String?
}

/**
 * The instant commands (frontend/src/lib/commands.ts), as far as iOS lets an app go. It has no
 * public way to set a Clock alarm or timer, change the volume, press another app's play button
 * or open Settings pages: those say so instead of pretending. Timers and reminders become
 * notifications from Ultron.
 */
class CommandPlugin: Plugin {
  // ponytail: well-known app links only; iOS lists no installed apps. Add a name when someone asks for it.
  private let apps: [String: String] = [
    "whatsapp": "whatsapp://", "youtube": "youtube://", "instagram": "instagram://", "spotify": "spotify://",
    "telegram": "tg://", "gmail": "googlegmail://", "maps": "maps://", "google maps": "comgooglemaps://",
    "music": "music://", "apple music": "music://", "mail": "message://", "photos": "photos-redirect://",
    "calendar": "calshow://", "safari": "x-web-search://", "facebook": "fb://", "x": "twitter://",
    "twitter": "twitter://", "netflix": "nflx://", "settings": UIApplication.openSettingsURLString,
  ]
  private let lookups = ["web": "https://html.duckduckgo.com/html/?q=", "news": "https://news.google.com/rss/search?q="]

  @objc public func run(_ invoke: Invoke) throws {
    let a = try invoke.parseArgs(CommandArgs.self)
    let text = a.text ?? ""
    let answer = { (said: String?) in invoke.resolve(said.map { ["said": $0] } ?? [:]) }
    switch a.action {
    case "open":
      let want = text.trimmingCharacters(in: .whitespaces).lowercased()
      guard let link = apps[want], let url = URL(string: link) else { return answer(nil) }
      DispatchQueue.main.async {
        UIApplication.shared.open(url) { ok in answer(ok ? "Opening \(text)." : "\(text) isn't on this iPhone.") }
      }
    case "settings":
      openPage(URL(string: UIApplication.openSettingsURLString)!)
      answer("iPhone lets me open only Ultron's own settings. The rest are in the Settings app.")
    case "alarm", "remindat":
      guard let h = a.hour, let m = a.minute, (0...23).contains(h), (0...59).contains(m) else { return answer(nil) }
      var at = DateComponents()
      (at.hour, at.minute) = (h, m)
      remind(a.action == "alarm" ? "Alarm" : text, UNCalendarNotificationTrigger(dateMatching: at, repeats: false)) { ok in
        answer(ok ? "I'll send you a notification at \(clock(h, m)). iPhone doesn't let apps set Clock alarms." : notifyOff)
      }
    case "timer", "remindin":
      guard let s = a.number, (1...86400).contains(s) else { return answer(nil) }
      remind(a.action == "timer" ? "Time's up" : text, UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(s), repeats: false)) { ok in
        answer(ok ? "I'll send you a notification in \(span(s))." : notifyOff)
      }
    case "pause", "play", "next", "previous":
      answer("iPhone doesn't let apps control other apps' music. Use Control Center or the music app.")
    case "louder", "quieter", "volume":
      answer("iPhone doesn't let apps change the volume. Use the side buttons.")
    case "torch":
      answer(torch(a.number == 1))
    case "battery":
      DispatchQueue.main.async {
        let d = UIDevice.current
        d.isBatteryMonitoringEnabled = true
        let charging = d.batteryState == .charging || d.batteryState == .full
        answer("Your battery is at \(Int((d.batteryLevel * 100).rounded())) percent\(charging ? ", and charging" : "").")
      }
    case "call":
      guard text.range(of: #"^\+?\d{3,15}$"#, options: .regularExpression) != nil, let url = URL(string: "tel://\(text)") else { return answer(nil) }
      openPage(url)  // iOS asks you before it calls
      answer("Press call when you're ready.")
    case "playthis":
      let what = String(text.prefix(100))
      guard !what.isEmpty, let q = what.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
        let url = URL(string: "https://www.youtube.com/results?search_query=\(q)")
      else { return answer(nil) }
      openPage(url)
      answer("Here is \(what) on YouTube.")
    default:
      answer(nil)  // the sentence goes to the AI
    }
  }


  private func remind(_ text: String, _ when: UNNotificationTrigger, _ done: @escaping (Bool) -> Void) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound]) { ok, _ in
      guard ok else { return done(false) }
      let note = UNMutableNotificationContent()
      note.title = "Ultron"
      note.body = text.isEmpty ? "Reminder" : text
      note.sound = .default
      center.add(UNNotificationRequest(identifier: UUID().uuidString, content: note, trigger: when)) { done($0 == nil) }
    }
  }

  private func torch(_ on: Bool) -> String {
    guard let light = AVCaptureDevice.default(for: .video), light.hasTorch else { return "This iPhone has no flashlight." }
    do {
      try light.lockForConfiguration()
      light.torchMode = on ? .on : .off
      light.unlockForConfiguration()
      return on ? "Flashlight on." : "Flashlight off."
    } catch {
      return "The camera is busy, so I can't switch the flashlight."
    }
  }

  /** A search page or news feed for frontend/src/lib/skills.ts. Only these two addresses, and no redirects. */
  @objc public func lookup(_ invoke: Invoke) throws {
    let a = try invoke.parseArgs(LookupArgs.self)
    guard let base = lookups[a.kind] else { return invoke.reject("Unknown lookup") }
    let india = Locale.current.region?.identifier == "IN"
    let where_ = a.kind == "news" ? (india ? "&hl=en-IN&gl=IN&ceid=IN:en" : "&hl=en-US&gl=US&ceid=US:en") : ""
    let query = String((a.query ?? "").prefix(200))
    let q = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
    let link = a.kind == "news" && query.trimmingCharacters(in: .whitespaces).isEmpty
      ? "https://news.google.com/rss?\(where_.dropFirst())" : base + q + where_
    guard let url = URL(string: link) else { return invoke.reject("lookup failed") }
    var req = URLRequest(url: url, timeoutInterval: 8)
    req.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148", forHTTPHeaderField: "User-Agent")
    Task {
      do {
        let (data, res) = try await URLSession.shared.data(for: req, delegate: NoRedirect())
        guard (res as? HTTPURLResponse)?.statusCode == 200 else { return invoke.reject("lookup failed") }
        invoke.resolve(["page": String(String(decoding: data, as: UTF8.self).prefix(400_000))])
      } catch {
        invoke.reject("lookup failed")
      }
    }
  }
}

private let notifyOff = "Allow notifications for Ultron in Settings first."

private func clock(_ h: Int, _ m: Int) -> String {
  "\(h % 12 == 0 ? 12 : h % 12):\(String(format: "%02d", m)) \(h < 12 ? "AM" : "PM")"
}
private func span(_ s: Int) -> String {
  [(s / 3600, "hour"), (s / 60 % 60, "minute"), (s % 60, "second")].filter { $0.0 > 0 }
    .map { "\($0.0) \($0.1)\($0.0 == 1 ? "" : "s")" }.joined(separator: " ")
}

@_cdecl("init_plugin_ultronbrain")
func initBrain() -> Plugin { BrainPlugin() }
@_cdecl("init_plugin_ultronvoice")
func initVoice() -> Plugin { VoicePlugin() }
@_cdecl("init_plugin_ultroncommand")
func initCommand() -> Plugin { CommandPlugin() }
