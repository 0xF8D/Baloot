// بلوت — © 0xF8D & Voidenns
// الشاشة الرئيسية

import SwiftUI
import UIKit

/// يثبّت اتجاه «+٢٠» داخل النص العربي
func plus(_ v: Int) -> String { "\u{2066}+\(AR.n(v))\u{2069}" }

/// وقت بصيغة د:ثث بالأرقام العربية
func timeStr(_ s: Int) -> String {
    let m = s / 60, c = s % 60
    return "\u{2066}" + AR.n(m) + ":" + (c < 10 ? "٠" + AR.n(c) : AR.n(c)) + "\u{2069}"
}

/// يفتح شيت المشاركة في الآيفون بعناصر جاهزة
func shareItems(_ items: [Any]) {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
          let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else { return }
    var top: UIViewController = root
    while let p = top.presentedViewController { top = p }
    let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if let pop = vc.popoverPresentationController {
        pop.sourceView = top.view
        pop.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        pop.permittedArrowDirections = []
    }
    top.present(vc, animated: true)
}

// MARK: - الهيدر

struct HeaderView: View {
    @Environment(\.theme) private var t
    @Binding var showSettings: Bool

    init(showSettings: Binding<Bool>) {
        self._showSettings = showSettings
    }

    var body: some View {
        switch t.kind {
        case .lux:
            VStack(spacing: 0) {
                GoldFoil().frame(height: 5)
                HStack(spacing: 8) {
                    BalootMark(kind: .lux, size: 42)
                    HStack(spacing: 8) {
                        GoldRule()
                        DiamondShape().fill(Color(hex: 0xA8823A)).frame(width: 11, height: 11)
                        Text("شيريا").font(t.head(34)).foregroundStyle(t.ink).lineLimit(1).fixedSize()
                        DiamondShape().fill(Color(hex: 0xA8823A)).frame(width: 11, height: 11)
                        GoldRule()
                    }
                    gear
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)
            }
        case .sadu:
            VStack(spacing: 0) {
                ZigzagStrip(size: 10, fg: Color(hex: 0xC9A24F), bg: Color(hex: 0x5E6B3A))
                HStack(spacing: 10) {
                    BalootMark(kind: .sadu, size: 42)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("شيريا").font(t.head(30)).foregroundStyle(t.ink).lineLimit(1).minimumScaleFactor(0.7)
                        Text("الصكّة على ١٥٢").font(t.heavy(11)).tracking(1.5).foregroundStyle(t.gold)
                    }
                    Spacer()
                    gear
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                Rectangle().fill(t.line).frame(height: 1)
            }
        case .qahwa:
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    BalootMark(kind: .qahwa, size: 42)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("شيريا").font(t.head(32)).foregroundStyle(t.gold).lineLimit(1).minimumScaleFactor(0.7)
                        Text("الصكّة على ١٥٢").font(t.heavy(11)).tracking(1.5).foregroundStyle(Color(hex: 0xB6A085))
                    }
                    Spacer()
                    gear
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color(hex: 0x3A2317).ignoresSafeArea(edges: .top))
                PodsStrip()
            }
        }
    }

    private var gear: some View {
        Button {
            Haptic.tap()
            showSettings = true
        } label: {
            Image(systemName: "gearshape")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(t.gearColor)
                .frame(width: 44, height: 44)
                .background(t.gearBg, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("الإعدادات")
    }
}

// MARK: - النتيجة

struct ScoreView: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game

    private func total(_ team: Team) -> Int { team == .us ? game.usTotal : game.themTotal }
    private func last(_ team: Team) -> Int { team == .us ? (game.rounds.last?.us ?? 0) : (game.rounds.last?.them ?? 0) }
    private func names(_ team: Team) -> String { team == .us ? game.teamUs : game.teamThem }
    private func label(_ team: Team) -> String { team == .us ? "لنا" : "لهم" }

    var body: some View {
        switch t.kind {
        case .lux:
            HStack(spacing: 10) {
                luxCard(.us, dark: true)
                luxCard(.them, dark: false)
            }
        case .sadu, .qahwa:
            HStack(spacing: 10) {
                filledCard(.us)
                filledCard(.them)
            }
        }
    }

    /// بطاقة معبّأة: «لنا» بلون التمييز، «لهم» بطاقة الخلفية — تتبع ألوان الثيم
    private func filledCard(_ team: Team) -> some View {
        let us = team == .us
        return VStack(spacing: 1) {
            Text(label(team)).font(t.heavy(13))
                .foregroundStyle(us ? t.accInk.opacity(0.9) : t.sub)
            Text(names(team).isEmpty ? " " : names(team)).font(t.body(11)).lineLimit(1)
                .foregroundStyle(us ? t.accInk.opacity(0.75) : t.sub)
            Text(AR.n(total(team))).font(t.num(48))
                .foregroundStyle(us ? t.accInk : t.ink)
                .contentTransition(.numericText())
            Text(plus(last(team))).font(t.heavy(14))
                .padding(.horizontal, 12).padding(.vertical, 2)
                .foregroundStyle(us ? t.accInk : t.acc)
                .background(us ? t.accInk.opacity(0.16) : t.field, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10).padding(4)
        .background(us ? t.acc : t.card, in: t.shape(true))
        .overlay(t.shape(true).stroke(us ? Color.clear : t.line, lineWidth: 1))
        .shadow(color: .black.opacity(us ? 0.14 : 0.05), radius: 6, y: 3)
    }

    private func luxCard(_ team: Team, dark: Bool) -> some View {
        VStack(spacing: 1) {
            Text(label(team)).font(t.heavy(13))
                .foregroundStyle(dark ? Color(hex: 0xD9BC7A) : t.sub)
            Text(names(team).isEmpty ? " " : names(team)).font(t.body(11)).lineLimit(1)
                .foregroundStyle(dark ? Color(hex: 0xBFAE88) : t.sub)
            Text(AR.n(total(team))).font(t.num(50))
                .foregroundStyle(dark ? Color(hex: 0xF3E4BC) : t.ink)
                .contentTransition(.numericText())
            Text(plus(last(team))).font(t.heavy(14))
                .padding(.horizontal, 12).padding(.vertical, 2)
                .foregroundStyle(dark ? Color(hex: 0xE9D39B) : t.ink)
                .background(dark ? Color(hex: 0x2A2520) : Color(hex: 0xF1E8D4), in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color(hex: 0xA8823A), lineWidth: 1))
        .padding(4)
        .background(dark ? Color(hex: 0x141210) : Color(hex: 0xFFFDF8), in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(dark ? 0.18 : 0.06), radius: 6, y: 3)
    }

    private func saduHalf(_ team: Team) -> some View {
        let wine = Color(hex: 0x7E1F1A), black = Color(hex: 0x1C1410)
        let c = team == .us ? wine : black
        return VStack(spacing: 1) {
            Text(label(team)).font(t.heavy(13)).foregroundStyle(c)
            Text(names(team).isEmpty ? " " : names(team)).font(t.body(11)).lineLimit(1).foregroundStyle(t.sub)
            Text(AR.n(total(team))).font(t.num(48)).foregroundStyle(c)
                .contentTransition(.numericText())
            Text(plus(last(team))).font(t.heavy(14))
                .padding(.horizontal, 12).padding(.vertical, 2)
                .foregroundStyle(Color(hex: 0xFBF5EA))
                .background(c, in: RoundedRectangle(cornerRadius: 2))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    private func qahwaRow(_ team: Team, dark: Bool) -> some View {
        let saffron = Color(hex: 0xC98B2B), cardamom = Color(hex: 0x6F7D45), coffee = Color(hex: 0x3B2416)
        let frac = min(1, Double(total(team)) / Double(Game.target))
        let sub = names(team).isEmpty ? "باقي \(AR.n(max(0, Game.target - total(team))))" : names(team)
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(label(team)).font(t.heavy(15)).foregroundStyle(dark ? Color(hex: 0xF0C878) : coffee)
                Text(sub).font(t.body(11)).lineLimit(1).foregroundStyle(dark ? Color(hex: 0xE7D6BE) : t.sub)
            }
            .frame(width: 70, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(dark ? Color(hex: 0x5A3A26) : Color(hex: 0xEADBC6))
                        Capsule().fill(dark ? saffron : cardamom).frame(width: g.size.width * frac)
                    }
                }
                .frame(height: 8)
                Text(plus(last(team))).font(t.heavy(13))
                    .padding(.horizontal, 10).padding(.vertical, 1)
                    .foregroundStyle(dark ? Color(hex: 0x2A190F) : Color(hex: 0xFCF6EC))
                    .background(dark ? saffron : cardamom, in: Corners(tl: 10, tr: 3, br: 10, bl: 3))
            }
            Text(AR.n(total(team))).font(t.num(44))
                .foregroundStyle(dark ? Color(hex: 0xFCF6EC) : coffee)
                .frame(minWidth: 66, alignment: .trailing)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(dark ? coffee : Color(hex: 0xFCF6EC), in: t.shape(true))
        .overlay { if !dark { t.shape(true).stroke(coffee, lineWidth: 1.5) } }
    }
}

// MARK: - مكونات مشتركة

struct Seg<V: Hashable>: View {
    @Environment(\.theme) private var t
    let items: [(V, String)]
    let selected: V
    let pick: (V) -> Void

    var body: some View {
        HStack(spacing: 3) {
            ForEach(items.indices, id: \.self) { i in
                let on = items[i].0 == selected
                Button {
                    Haptic.tap()
                    withAnimation(.easeOut(duration: 0.15)) { pick(items[i].0) }
                } label: {
                    Text(items[i].1)
                        .font(t.heavy(15))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(on ? t.accInk : t.ink)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(on ? t.acc : Color.clear, in: t.shape())
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(3)
        .background(t.field, in: t.shape())
        .overlay(t.shape().stroke(t.line, lineWidth: 1))
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, w: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > maxW {
                x = 0
                y += rowH + spacing
                rowH = 0
            }
            x += s.width + spacing
            rowH = max(rowH, s.height)
            w = max(w, x - spacing)
        }
        return CGSize(width: proposal.width ?? w, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX {
                x = bounds.minX
                y += rowH + spacing
                rowH = 0
            }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}

// MARK: - إدخال الجولة

struct EntryCard: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game
    @EnvironmentObject var prefs: Prefs
    @FocusState private var focused: Bool

    var body: some View {
        let p = game.preview()
        VStack(spacing: 8) {
            if game.simple {
                HStack(spacing: 8) {
                    manualField("لنا", text: Binding(get: { game.manualUs }, set: { game.setManualUs($0) }))
                    manualField("لهم", text: Binding(get: { game.manualThem }, set: { game.setManualThem($0) }))
                }
            } else {
            HStack(spacing: 8) {
                Seg(items: [(Mode.sun, "صن"), (Mode.hokm, "حكم")], selected: game.mode) { game.setMode($0) }
                Seg(items: [(Team.us, "اشترينا"), (Team.them, "اشتروا")], selected: game.buyer) { game.buyer = $0 }
            }

            HStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("أبناطنا").font(t.heavy(12)).foregroundStyle(t.sub)
                    TextField("٠", text: Binding(get: { game.abnat }, set: { game.setAbnat($0) }))
                        .keyboardType(.numberPad)
                        .focused($focused)
                        .font(t.num(24))
                        .foregroundStyle(t.ink)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(t.field, in: t.shape())
                .overlay(t.shape().stroke(t.acc, lineWidth: 1.5))
                .onTapGesture { focused = true }

                HStack(spacing: 8) {
                    Text("أبناطهم").font(t.heavy(12)).foregroundStyle(t.sub)
                    Spacer(minLength: 0)
                    Text(game.abnat.isEmpty ? "—" : AR.n(game.totalAbnat - game.abnatValue))
                        .font(t.num(24))
                        .foregroundStyle(t.sub)
                }
                .padding(.horizontal, 12)
                .frame(height: 46)
                .overlay(t.shape().stroke(t.line, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
            }

            projects

            if !game.projs.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(game.projs) { e in
                        Button {
                            Haptic.tap()
                            withAnimation { game.removeProject(e) }
                        } label: {
                            HStack(spacing: 6) {
                                Text("\(e.proj.label) · \(e.team == .us ? "لنا" : "لهم")")
                                Image(systemName: "xmark").font(.system(size: 10, weight: .bold))
                            }
                            .font(t.heavy(13))
                            .padding(.horizontal, 12)
                            .frame(height: 34)
                            .foregroundStyle(e.team == .us ? t.accInk : t.altInk)
                            .background(e.team == .us ? t.acc : t.alt, in: t.shape())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("احذف \(e.proj.label)")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let pt = game.projTeam {
                    let w = pt == .us ? "لنا" : "لهم"
                    Text("المشاريع هذي الجولة \(w) · أي مشروع بعده ينحسب \(w)")
                        .font(t.body(12))
                        .foregroundStyle(t.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            HStack(spacing: 8) {
                // عادي (زر لحاله، يرجّع المضاعفة) — على اليمين
                Button {
                    Haptic.tap()
                    withAnimation(.easeOut(duration: 0.15)) { game.mult = .normal }
                } label: {
                    Text("عادي")
                        .font(t.heavy(16))
                        .foregroundStyle(game.mult == .normal ? t.accInk : t.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(game.mult == .normal ? t.acc : t.field, in: t.shape())
                        .overlay(t.shape().stroke(game.mult == .normal ? t.acc : t.line,
                                                  lineWidth: game.mult == .normal ? 1.5 : 1))
                }
                .buttonStyle(.plain)

                // المضاعفة الدوّارة: دبل ← ثري ← فور ← قهوة
                Button {
                    Haptic.tap()
                    withAnimation(.easeOut(duration: 0.15)) { game.cycleMult() }
                } label: {
                    let on = game.mult != .normal
                    Text(on ? game.mult.label : "دبل")
                        .font(t.heavy(16))
                        .foregroundStyle(on ? t.accInk : t.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(on ? t.acc : t.field, in: t.shape())
                        .overlay(t.shape().stroke(on ? t.acc : t.line, lineWidth: on ? 1.5 : 1))
                }
                .buttonStyle(.plain)
            }
            } // نهاية وضع حسبة الأبناط

            Button(action: record) {
                HStack {
                    Text("سجّل الجولة").font(t.head(22))
                    Spacer()
                    Text("لنا \(plus(p.us)) · لهم \(plus(p.them))").font(t.body(14)).opacity(0.85)
                }
                .padding(.horizontal, 16)
                .frame(height: 52)
                .foregroundStyle(t.accInk)
                .background(
                    ZStack {
                        t.shape().fill(t.alt)
                        t.shape().fill(t.acc).padding(.bottom, 3)
                    }
                )
                .opacity(game.canRecord ? 1 : 0.6)
            }
            .buttonStyle(.plain)

            // مشاركة الجولة (تحت زر التسجيل) — بث مباشر على الموقع
            Button {
                Haptic.tap()
                if BalootCloud.configured {
                    let code = game.startShare()
                    shareItems(["تابع صكّة بلوت مباشرة 🔴\n\(game.shareLink)\nالكود: \(code)"])
                } else {
                    // بدون سيرفر: نشارك النشرة نص
                    let us = game.teamUs.isEmpty ? "لنا" : game.teamUs
                    let them = game.teamThem.isEmpty ? "لهم" : game.teamThem
                    let head = "بلوت — \(us) \(AR.n(game.usTotal)) · \(them) \(AR.n(game.themTotal))"
                    let log = game.rounds.enumerated()
                        .map { "\(AR.n($0.offset + 1)). \($0.element.note) — \(AR.n($0.element.us)) / \(AR.n($0.element.them))" }
                        .joined(separator: "\n")
                    shareItems([head + (log.isEmpty ? "" : "\n\n" + log)])
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.system(size: 16, weight: .bold))
                    Text("شارك النشرة المباشرة").font(t.head(20))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .foregroundStyle(game.isSharing ? t.accInk : t.ink)
                .background(game.isSharing ? t.acc : t.field, in: t.shape())
                .overlay(t.shape().stroke(game.isSharing ? t.acc : t.line, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(t.card, in: t.shape(true))
        .overlay(t.shape(true).stroke(t.line, lineWidth: 1))
        .shadow(color: Color(hex: 0x3C2814).opacity(0.06), radius: 8, y: 4)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("تم") { focused = false }
            }
        }
    }

    @ViewBuilder private var projects: some View {
        if let a = game.asking {
            HStack(spacing: 6) {
                Text("\(a.label) لمين؟")
                    .font(t.heavy(15))
                    .foregroundStyle(t.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 6)
                Button { Haptic.tap(); withAnimation { game.addProject(.us) } } label: {
                    Text("لنا").font(t.heavy(15)).padding(.horizontal, 18).frame(height: 36)
                        .foregroundStyle(t.accInk).background(t.acc, in: t.shape())
                }.buttonStyle(.plain)
                Button { Haptic.tap(); withAnimation { game.addProject(.them) } } label: {
                    Text("لهم").font(t.heavy(15)).padding(.horizontal, 18).frame(height: 36)
                        .foregroundStyle(t.altInk).background(t.alt, in: t.shape())
                }.buttonStyle(.plain)
                Button { withAnimation { game.asking = nil } } label: {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .bold))
                        .foregroundStyle(t.sub).frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("إلغاء")
            }
            .padding(.horizontal, 4)
            .frame(height: 44)
            .background(t.field, in: t.shape())
            .overlay(t.shape().stroke(t.alt, lineWidth: 1.5))
        } else {
            HStack(spacing: 5) {
                ForEach(Proj.available(game.mode)) { pr in
                    Button {
                        Haptic.tap()
                        withAnimation(.easeOut(duration: 0.15)) { game.tapProject(pr) }
                    } label: {
                        Text(pr.label)
                            .font(t.body(14))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundStyle(t.ink)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(t.field, in: t.shape())
                            .overlay(t.shape().stroke(t.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func manualField(_ title: String, text: Binding<String>) -> some View {
        HStack(spacing: 8) {
            Text(title).font(t.heavy(13)).foregroundStyle(t.sub)
            TextField("٠", text: text)
                .keyboardType(.numberPad)
                .focused($focused)
                .font(t.num(24))
                .foregroundStyle(t.ink)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 12)
        .frame(height: 46)
        .background(t.field, in: t.shape())
        .overlay(t.shape().stroke(t.acc, lineWidth: 1.5))
        .onTapGesture { focused = true }
    }

    private func record() {
        focused = false
        guard game.canRecord else { Haptic.tap(); return }
        let wasOver = game.isOver
        withAnimation(.easeOut(duration: 0.3)) { game.record() }
        Haptic.record()
        if game.isOver && !wasOver { Haptic.win() }
    }
}

// MARK: - السجل

struct HistoryView: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game

    var body: some View {
        VStack(spacing: 3) {
            HStack(spacing: 8) {
                Text("الجولة").frame(maxWidth: .infinity, alignment: .leading)
                Text("لنا").frame(width: 46)
                Text("لهم").frame(width: 46)
                Text("الوقت").frame(width: 52)
            }
            .font(t.heavy(13))
            .foregroundStyle(t.sub)
            .padding(.horizontal, 12)

            if game.rounds.isEmpty {
                Text("ما فيه جولات للحين, سجّل أول جولة")
                    .font(t.body(13))
                    .foregroundStyle(t.sub)
                    .padding(.vertical, 18)
            }

            let items = Array(Array(game.rounds.enumerated()).reversed())
            ForEach(items, id: \.element.id) { item in
                let first = item.offset == game.rounds.count - 1
                HStack(spacing: 8) {
                    Text(item.element.note).lineLimit(1).minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(AR.n(item.element.us)).font(t.num(20)).foregroundStyle(t.acc).frame(width: 46)
                    Text(AR.n(item.element.them)).font(t.num(20)).foregroundStyle(t.ink).frame(width: 46)
                    Text(timeStr(item.element.secs ?? 0)).font(t.num(14)).foregroundStyle(t.sub).frame(width: 52)
                }
                .font(first ? t.heavy(16) : t.heavy(15))
                .foregroundStyle(t.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(first ? t.card : Color.clear, in: t.shape())
                .overlay { if first { t.shape().stroke(t.alt, lineWidth: 1.5) } }
                .overlay(alignment: .bottom) {
                    if !first { Rectangle().fill(t.line.opacity(0.6)).frame(height: 1).padding(.horizontal, 8) }
                }
            }
        }
    }
}

// MARK: - ختم نهاية الصكّة

struct StampOverlay: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game
    @State private var shown = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture { game.stampClosed = true }
            VStack(spacing: 28) {
                ZStack {
                    Circle().fill(t.card)
                    Circle().stroke(t.stamp, lineWidth: 5)
                    Circle().stroke(t.stamp, lineWidth: 2.5).padding(9)
                    VStack(spacing: 0) {
                        Text("✦ انتهت الصكّة ✦").font(t.heavy(15)).tracking(1)
                        Text(game.winner == .them ? "لهم" : "لنا").font(t.head(76))
                        Text("\(AR.n(game.usTotal)) — \(AR.n(game.themTotal))").font(t.heavy(16))
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 18)
                    .overlay(alignment: .top) { Rectangle().fill(t.stamp).frame(height: 2) }
                    .overlay(alignment: .bottom) { Rectangle().fill(t.stamp).frame(height: 2) }
                    .foregroundStyle(t.stamp)
                }
                .frame(width: 250, height: 250)
                .shadow(color: .black.opacity(0.35), radius: 20, y: 12)
                .rotationEffect(.degrees(-14))
                .scaleEffect(shown ? 1 : 2.4)
                .opacity(shown ? 1 : 0)

                HStack(spacing: 10) {
                    Button {
                        withAnimation { game.reset() }
                    } label: {
                        Text("صكّة جديدة").font(t.heavy(16)).padding(.horizontal, 24).frame(height: 50)
                            .foregroundStyle(t.accInk).background(t.acc, in: t.shape())
                    }
                    .buttonStyle(.plain)
                    Button {
                        withAnimation { game.stampClosed = true }
                    } label: {
                        Text("إغلاق").font(t.heavy(16)).padding(.horizontal, 24).frame(height: 50)
                            .foregroundStyle(t.card)
                            .overlay(t.shape().stroke(t.card, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
                .opacity(shown ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { shown = true }
        }
    }
}
