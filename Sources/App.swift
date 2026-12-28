// بلوت — © 0xF8D & Voidenns

import SwiftUI

@main
struct BalootApp: App {
    @StateObject private var prefs = Prefs.shared
    @StateObject private var game = Game.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(prefs)
                .environmentObject(game)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar-SA"))
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var prefs: Prefs
    @EnvironmentObject var game: Game
    @State private var showSettings = false
    @State private var showIntro = true
    @AppStorage("baloot.modeChosen") private var modeChosen = false

    var body: some View {
        let t = Theme.of(prefs.theme)
        ZStack {
            BackgroundPattern(kind: prefs.theme)

            VStack(spacing: 0) {
                HeaderView(showSettings: $showSettings)
                ScrollView {
                    VStack(spacing: 10) {
                        TimelineView(.periodic(from: .now, by: 1)) { ctx in
                            let s = max(0, Int(ctx.date.timeIntervalSince(game.roundStart)))
                            Label(timeStr(s), systemImage: "timer")
                                .font(t.num(14))
                                .foregroundStyle(t.sub)
                        }
                        ScoreView()
                        HistoryView()
                        if game.isOver && game.stampClosed {
                            Text(game.winner == .us ? "انتهت الصكّة لنا" : "انتهت الصكّة لهم")
                                .font(t.head(22))
                                .foregroundStyle(t.accInk)
                                .frame(maxWidth: .infinity)
                                .padding(8)
                                .background(t.acc, in: t.shape())
                        }
                        EntryCard()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
                .scrollDismissesKeyboard(.interactively)
            }

            if game.isOver && !game.stampClosed {
                StampOverlay()
                    .transition(.opacity)
                    .zIndex(2)
            }

            if !showIntro && !modeChosen {
                ModePickerView { s in
                    withAnimation { game.simple = s; modeChosen = true }
                }
                .transition(.opacity)
                .zIndex(9)
            }

            if showIntro {
                IntroView(kind: prefs.theme) {
                    withAnimation(.easeOut(duration: 0.45)) { showIntro = false }
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .environment(\.theme, t)
        .animation(.easeInOut(duration: 0.25), value: game.isOver && !game.stampClosed)
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(prefs)
                .environmentObject(game)
                .environment(\.layoutDirection, .rightToLeft)
                .presentationDetents([.large])
        }
    }
}

// MARK: - اختيار وضع الإدخال (أول فتح)

struct ModePickerView: View {
    @Environment(\.theme) private var t
    let choose: (Bool) -> Void

    var body: some View {
        ZStack {
            BackgroundPattern(kind: t.kind)
            VStack(spacing: 16) {
                Spacer()
                BalootMark(kind: t.kind, size: 64)
                Text("كيف تحب تحسب؟")
                    .font(t.head(30)).foregroundStyle(t.ink)
                Text("اختر طريقتك — تقدر تغيّرها أي وقت من الإعدادات")
                    .font(t.body(14)).foregroundStyle(t.sub)
                    .multilineTextAlignment(.center)
                VStack(spacing: 12) {
                    pick("حسبة الأبناط", "تختار حكم/صن وتدخل الأبناط، ويحسب تلقائي", false)
                    pick("سريع", "تدخل نقاط لنا/لهم مباشرة، مثل النشرة", true)
                }
                .padding(.top, 8)
                Spacer()
            }
            .padding(26)
            .frame(maxWidth: 440)
        }
    }

    private func pick(_ title: String, _ sub: String, _ simple: Bool) -> some View {
        Button {
            Haptic.record()
            choose(simple)
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(t.head(22)).foregroundStyle(t.ink)
                Text(sub).font(t.body(13)).foregroundStyle(t.sub)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(t.field, in: t.shape(true))
            .overlay(t.shape(true).stroke(t.acc, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}
