// بلوت — © 0xF8D & Voidenns

import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

enum ThemeKind: String, CaseIterable, Identifiable, Codable {
    case lux, sadu, qahwa

    var id: String { rawValue }

    var name: String {
        switch self {
        case .lux: return "الفاخر"
        case .sadu: return "خزامى"
        case .qahwa: return "قهوة"
        }
    }

    /// اسم الأيقونة البديلة في Assets (nil = الأيقونة الأساسية)
    var iconName: String? {
        switch self {
        case .lux: return nil
        case .sadu: return "AppIcon-Sadu"
        case .qahwa: return "AppIcon-Qahwa"
        }
    }
}

enum FontName {
    static let reem = "ReemKufi-Bold"
    static let ruqaa = "ArefRuqaa-Bold"
    static let amiri = "Amiri-Bold"
    static let lalezar = "Lalezar-Regular"
    static let tajawal = "Tajawal-Bold"
    static let tajawalHeavy = "Tajawal-ExtraBold"
    static let tajawalMedium = "Tajawal-Medium"
    static let cairo = "Cairo-ExtraBold"
}

struct Theme {
    let kind: ThemeKind
    let bg: Color
    let card: Color
    let field: Color
    let ink: Color
    let sub: Color
    let line: Color
    let acc: Color
    let accInk: Color
    let alt: Color
    let altInk: Color
    let gold: Color
    let headFont: String
    let numFont: String
    let bodyFont: String
    let bodyHeavy: String
    let r: CGFloat
    let R: CGFloat
    let leaf: Bool
    let logoBg: Color
    let logoFrame: Color
    let logoText: Color
    let stamp: Color
    let gearColor: Color
    let gearBg: Color

    func head(_ s: CGFloat) -> Font { .custom(headFont, size: s) }
    func num(_ s: CGFloat) -> Font { .custom(numFont, size: s) }
    func body(_ s: CGFloat) -> Font { .custom(bodyFont, size: s) }
    func heavy(_ s: CGFloat) -> Font { .custom(bodyHeavy, size: s) }

    /// big = البطاقات، small = الأزرار والخانات
    func shape(_ big: Bool = false) -> Corners {
        if leaf {
            return big ? Corners(tl: 24, tr: 8, br: 24, bl: 8) : Corners(tl: 14, tr: 4, br: 14, bl: 4)
        }
        let v = big ? R : r
        return Corners(tl: v, tr: v, br: v, bl: v)
    }

    static func of(_ k: ThemeKind) -> Theme {
        switch k {
        case .lux:
            return Theme(kind: k,
                         bg: Color(hex: 0xE2E2E2), card: Color(hex: 0xFFFFFF), field: Color(hex: 0xECECEC),
                         ink: Color(hex: 0x1A1A1A), sub: Color(hex: 0x6E6E6E), line: Color(hex: 0xD2D2D2),
                         acc: Color(hex: 0x1A1A1A), accInk: Color(hex: 0xF4F4F4),
                         alt: Color(hex: 0xA8823A), altInk: Color(hex: 0x1A1A1A), gold: Color(hex: 0xA8823A),
                         headFont: FontName.cairo, numFont: FontName.tajawalHeavy,
                         bodyFont: FontName.tajawal, bodyHeavy: FontName.tajawalHeavy,
                         r: 10, R: 16, leaf: false,
                         logoBg: Color(hex: 0x1A1A1A), logoFrame: Color(hex: 0xC9A659), logoText: Color(hex: 0xF3E4BC),
                         stamp: Color(hex: 0x8C6A2C),
                         gearColor: Color(hex: 0x1A1A1A), gearBg: Color(hex: 0x1A1A1A, alpha: 0.06))
        case .sadu:
            return Theme(kind: k,
                         bg: Color(hex: 0xF4F1E6), card: Color(hex: 0xFFFFFF), field: Color(hex: 0xECEADC),
                         ink: Color(hex: 0x26281A), sub: Color(hex: 0x6B6A4A), line: Color(hex: 0xE1DDC9),
                         acc: Color(hex: 0x5E6B3A), accInk: Color(hex: 0xFFFFFF),
                         alt: Color(hex: 0x26281A), altInk: Color(hex: 0xF4F1E6), gold: Color(hex: 0xC9A24F),
                         headFont: FontName.cairo, numFont: FontName.tajawalHeavy,
                         bodyFont: FontName.tajawal, bodyHeavy: FontName.tajawalHeavy,
                         r: 12, R: 20, leaf: false,
                         logoBg: Color(hex: 0x26281A), logoFrame: Color(hex: 0xC9A24F), logoText: Color(hex: 0xEFE6C8),
                         stamp: Color(hex: 0x5E6B3A),
                         gearColor: Color(hex: 0x5E6B3A), gearBg: Color(hex: 0x5E6B3A, alpha: 0.09))
        case .qahwa:
            return Theme(kind: k,
                         bg: Color(hex: 0x221510), card: Color(hex: 0x2F1E14), field: Color(hex: 0x3A2619),
                         ink: Color(hex: 0xF2E4CE), sub: Color(hex: 0xB6A085), line: Color(hex: 0x4A3220),
                         acc: Color(hex: 0xC98B2B), accInk: Color(hex: 0x241610),
                         alt: Color(hex: 0x3A2619), altInk: Color(hex: 0xF2E4CE), gold: Color(hex: 0xE0B050),
                         headFont: FontName.cairo, numFont: FontName.tajawalHeavy,
                         bodyFont: FontName.tajawal, bodyHeavy: FontName.tajawalHeavy,
                         r: 12, R: 20, leaf: false,
                         logoBg: Color(hex: 0x241610), logoFrame: Color(hex: 0xC98B2B), logoText: Color(hex: 0xF2E4CE),
                         stamp: Color(hex: 0xC98B2B),
                         gearColor: Color(hex: 0xE0B050), gearBg: Color.white.opacity(0.10))
        }
    }
}

private struct ThemeKey: EnvironmentKey {
    static let defaultValue = Theme.of(.lux)
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

/// مستطيل بزوايا مختلفة (يشتغل من iOS 16)
struct Corners: Shape {
    var tl: CGFloat
    var tr: CGFloat
    var br: CGFloat
    var bl: CGFloat

    func path(in rect: CGRect) -> Path {
        let m = min(rect.width, rect.height) / 2
        let tl = min(self.tl, m), tr = min(self.tr, m), br = min(self.br, m), bl = min(self.bl, m)
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr), radius: tr,
                 startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        p.addArc(center: CGPoint(x: rect.maxX - br, y: rect.maxY - br), radius: br,
                 startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        p.addArc(center: CGPoint(x: rect.minX + bl, y: rect.maxY - bl), radius: bl,
                 startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        p.addArc(center: CGPoint(x: rect.minX + tl, y: rect.minY + tl), radius: tl,
                 startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

/// شريط ذهبي لامع
struct GoldFoil: View {
    var body: some View {
        LinearGradient(colors: [Color(hex: 0x8C6A2C), Color(hex: 0xE3C887), Color(hex: 0xA8823A),
                                Color(hex: 0xE9D39B), Color(hex: 0x8C6A2C)],
                       startPoint: .leading, endPoint: .trailing)
    }
}

/// أرقام عربية
enum AR {
    static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "ar-SA@numbers=arab")
        f.numberStyle = .none
        return f
    }()

    static func n(_ v: Int) -> String {
        formatter.string(from: NSNumber(value: v)) ?? "\(v)"
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func record() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func win() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}
