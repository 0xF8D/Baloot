// بلوت — © 0xF8D & Voidenns
// الإعدادات والصوت

import SwiftUI
import AVFoundation
import UIKit

enum VoiceStyle: String, CaseIterable, Identifiable, Codable {
    case fakhm, normal, hype
    var id: String { rawValue }

    var name: String {
        switch self {
        case .fakhm: return "فخم"
        case .normal: return "عادي"
        case .hype: return "حماسي"
        }
    }

    var desc: String {
        switch self {
        case .fakhm: return "هادي وعميق"
        case .normal: return "واضح"
        case .hype: return "سريع وعالي"
        }
    }

    var rate: Float {
        switch self {
        case .fakhm: return 0.85
        case .normal: return 1.0
        case .hype: return 1.12
        }
    }

    var pitch: Float {
        switch self {
        case .fakhm: return 0.75
        case .normal: return 1.0
        case .hype: return 1.3
        }
    }
}

final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    @Published var theme: ThemeKind { didSet { d.set(theme.rawValue, forKey: "theme") } }
    @Published var sound: Bool { didSet { d.set(sound, forKey: "sound") } }
    @Published var voiceStyle: VoiceStyle { didSet { d.set(voiceStyle.rawValue, forKey: "voiceStyle") } }
    @Published var voiceID: String { didSet { d.set(voiceID, forKey: "voiceID") } }

    init() {
        theme = ThemeKind(rawValue: d.string(forKey: "theme") ?? "") ?? .lux
        sound = d.object(forKey: "sound") as? Bool ?? true
        voiceStyle = VoiceStyle(rawValue: d.string(forKey: "voiceStyle") ?? "") ?? .fakhm
        voiceID = d.string(forKey: "voiceID") ?? ""
    }

    /// يغيّر الثيم ومعه أيقونة التطبيق
    func apply(_ k: ThemeKind) {
        theme = k
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != k.iconName else { return }
        app.setAlternateIconName(k.iconName) { _ in }
    }
}

final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    static var arabicVoices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("ar") }
            .sorted { $0.quality.rawValue > $1.quality.rawValue }
    }

    func score(us: Int, them: Int, prefs: Prefs, style: VoiceStyle? = nil, voiceID: String? = nil) {
        var text = "لنا \(us)، لهم \(them)"
        if us >= Game.target || them >= Game.target {
            text = (us >= them ? "انتهت الصكّة لنا! " : "انتهت الصكّة لهم! ") + text
        }
        say(text, style: style ?? prefs.voiceStyle, voiceID: voiceID ?? prefs.voiceID)
    }

    func say(_ text: String, style: VoiceStyle, voiceID: String) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        let u = AVSpeechUtterance(string: text)
        if !voiceID.isEmpty, let v = AVSpeechSynthesisVoice(identifier: voiceID) {
            u.voice = v
        } else {
            u.voice = AVSpeechSynthesisVoice(language: "ar-SA") ?? Speaker.arabicVoices.first
        }
        u.rate = AVSpeechUtteranceDefaultSpeechRate * style.rate
        u.pitchMultiplier = style.pitch
        synth.speak(u)
    }
}
