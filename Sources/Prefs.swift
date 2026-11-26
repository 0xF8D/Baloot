// بلوت — © 0xF8D & Voidenns
// الإعدادات

import SwiftUI
import UIKit

final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    @Published var theme: ThemeKind { didSet { d.set(theme.rawValue, forKey: "theme") } }

    init() {
        theme = ThemeKind(rawValue: d.string(forKey: "theme") ?? "") ?? .lux
    }

    /// يغيّر الثيم ومعه أيقونة التطبيق
    func apply(_ k: ThemeKind) {
        theme = k
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != k.iconName else { return }
        app.setAlternateIconName(k.iconName) { _ in }
    }
}
