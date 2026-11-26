// بلوت — © 0xF8D & Voidenns
// الإعدادات والصوت

import SwiftUI
import AVFoundation
import UIKit

final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    @Published var theme: ThemeKind { didSet { d.set(theme.rawValue, forKey: "theme") } }
    @Published var sound: Bool { didSet { d.set(sound, forKey: "sound") } }

    init() {
        theme = ThemeKind(rawValue: d.string(forKey: "theme") ?? "") ?? .lux
        sound = d.object(forKey: "sound") as? Bool ?? true
    }

    /// يغيّر الثيم ومعه أيقونة التطبيق
    func apply(_ k: ThemeKind) {
        theme = k
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != k.iconName else { return }
        app.setAlternateIconName(k.iconName) { _ in }
    }
}

/// يقرأ النتيجة بأفضل صوت عربي موجود في الجوال (السعودي أول، والمحسّن قبل العادي)
final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    private lazy var voice: AVSpeechSynthesisVoice? = {
        let arabic = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("ar") }
        func rank(_ v: AVSpeechSynthesisVoice) -> Int {
            (v.language == "ar-SA" ? 10 : 0) + v.quality.rawValue
        }
        return arabic.max { rank($0) < rank($1) } ?? AVSpeechSynthesisVoice(language: "ar-SA")
    }()

    func score(us: Int, them: Int) {
        var text = "لنا \(us)، لهم \(them)"
        if us >= Game.target || them >= Game.target {
            text = (us >= them ? "انتهت الصكّة لنا! " : "انتهت الصكّة لهم! ") + text
        }
        say(text)
    }

    func say(_ text: String) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        let u = AVSpeechUtterance(string: text)
        u.voice = voice
        u.rate = AVSpeechUtteranceDefaultSpeechRate
        synth.speak(u)
    }
}
