// بلوت — © 0xF8D & Voidenns
// سيري: «كم النشرة؟» — يقرأ النتيجة الحالية بالصوت

import AppIntents
import Foundation

struct CurrentScoreIntent: AppIntent {
    static var title: LocalizedStringResource = "كم النشرة"
    static var description = IntentDescription("يقول لك نتيجة الصكّة الحالية")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let u = UserDefaults.standard
        let us = u.integer(forKey: "score.us")
        let them = u.integer(forKey: "score.them")
        let dialog = "النشرة، لنا \(us)، ولهم \(them)"
        return .result(dialog: IntentDialog(stringLiteral: dialog))
    }
}

struct ShariyaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CurrentScoreIntent(),
            phrases: [
                "كم النشرة في \(.applicationName)",
                "نشرة \(.applicationName)",
                "كم نشرة \(.applicationName)",
                "وش النشرة في \(.applicationName)"
            ],
            shortTitle: "النشرة",
            systemImageName: "suit.club.fill"
        )
    }
}
