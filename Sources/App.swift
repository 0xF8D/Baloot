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

    var body: some View {
        let t = Theme.of(prefs.theme)
        ZStack {
            BackgroundPattern(kind: prefs.theme)

            VStack(spacing: 0) {
                HeaderView(showSettings: $showSettings)
                ScrollView {
                    VStack(spacing: 10) {
                        ScoreView()
                        Text("آخر جولة · \(game.rounds.last?.note ?? "—")")
                            .font(t.heavy(12))
                            .foregroundStyle(t.sub)
                            .lineLimit(1)
                        if game.isOver && game.stampClosed {
                            Text(game.winner == .us ? "انتهت الصكّة لنا" : "انتهت الصكّة لهم")
                                .font(t.head(22))
                                .foregroundStyle(t.accInk)
                                .frame(maxWidth: .infinity)
                                .padding(8)
                                .background(t.acc, in: t.shape())
                        }
                        EntryCard()
                        HistoryView()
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
