// بلوت — © 0xF8D & Voidenns
// الإعدادات ودق الولد

import SwiftUI
import AVFoundation

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var prefs: Prefs
    @EnvironmentObject var game: Game
    @State private var iconChanged = false
    @State private var voices: [AVSpeechSynthesisVoice] = []

    var body: some View {
        let t = Theme.of(prefs.theme)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 8) {
                        action("↶ تراجع آخر جولة", t) { game.undo(); dismiss() }
                        action("صكّة جديدة", t) { game.reset(); dismiss() }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        label("الثيم", t)
                        HStack(spacing: 8) {
                            ForEach(ThemeKind.allCases) { k in
                                Button {
                                    Haptic.tap()
                                    withAnimation { prefs.apply(k) }
                                    iconChanged = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { iconChanged = false }
                                } label: {
                                    HStack(spacing: 8) {
                                        BalootMark(kind: k, size: 26)
                                        Text(k.name).font(t.heavy(14))
                                    }
                                    .foregroundStyle(t.ink)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .background(t.field, in: t.shape())
                                    .overlay(t.shape().stroke(prefs.theme == k ? t.acc : t.line, lineWidth: prefs.theme == k ? 2 : 1))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(prefs.theme == k ? .isSelected : [])
                            }
                        }
                        HStack(spacing: 12) {
                            BalootMark(kind: prefs.theme, size: 56)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("أيقونة التطبيق").font(t.heavy(14)).foregroundStyle(t.ink)
                                Text(iconChanged ? "✓ تغيّرت أيقونة التطبيق" : "تتغير تلقائياً مع الثيم")
                                    .font(t.body(12)).foregroundStyle(t.sub)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(t.field, in: t.shape())
                        .overlay(t.shape().stroke(iconChanged ? t.alt : t.line, lineWidth: 1))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(isOn: $prefs.sound) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("الصوت").font(t.heavy(15)).foregroundStyle(t.ink)
                                Text("يقرأ النتيجة بعد كل تسجيل").font(t.body(12)).foregroundStyle(t.sub)
                            }
                        }
                        .tint(t.acc)

                        Text("اختر نبرة الصوت (اضغط تسمعها)").font(t.body(12)).foregroundStyle(t.sub)
                        HStack(spacing: 6) {
                            ForEach(VoiceStyle.allCases) { v in
                                let on = prefs.voiceStyle == v
                                Button {
                                    prefs.voiceStyle = v
                                    Speaker.shared.score(us: 22, them: 33, prefs: prefs, style: v)
                                } label: {
                                    VStack(spacing: 1) {
                                        Text("▶︎ \(v.name)").font(t.heavy(14))
                                        Text(v.desc).font(t.body(11)).opacity(0.8)
                                    }
                                    .foregroundStyle(on ? t.accInk : t.ink)
                                    .frame(maxWidth: .infinity, minHeight: 54)
                                    .background(on ? t.acc : t.card, in: t.shape())
                                    .overlay(t.shape().stroke(on ? t.acc : t.line, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if voices.isEmpty {
                            Text("يستخدم الصوت العربي الافتراضي في جوالك").font(t.body(12)).foregroundStyle(t.sub)
                        } else {
                            Text("الأصوات العربية في جوالك").font(t.body(12)).foregroundStyle(t.sub)
                            FlowLayout(spacing: 6) {
                                ForEach(voices, id: \.identifier) { v in
                                    let on = prefs.voiceID == v.identifier
                                    Button {
                                        prefs.voiceID = v.identifier
                                        Speaker.shared.score(us: 22, them: 33, prefs: prefs, voiceID: v.identifier)
                                    } label: {
                                        Text("▶︎ \(v.name)")
                                            .font(t.heavy(13))
                                            .foregroundStyle(t.ink)
                                            .padding(.horizontal, 12)
                                            .frame(height: 36)
                                            .background(t.card, in: t.shape())
                                            .overlay(t.shape().stroke(on ? t.acc : t.line, lineWidth: on ? 2 : 1))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(12)
                    .background(t.field, in: t.shape())
                    .overlay(t.shape().stroke(t.line, lineWidth: 1))

                    NavigationLink {
                        DqView { dismiss() }
                    } label: {
                        HStack {
                            Text("دق الولد 🎲").font(t.head(21))
                            Spacer()
                            Image(systemName: "chevron.forward").font(.system(size: 15, weight: .bold))
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .foregroundStyle(t.accInk)
                        .background(t.acc, in: t.shape())
                    }
                    .buttonStyle(.plain)

                    VStack(spacing: 6) {
                        Text("تم برمجته من قبل").font(t.body(12)).foregroundStyle(t.sub)
                        HStack(spacing: 10) {
                            Text("0xF8D")
                            Text("·").opacity(0.5)
                            Text("Voidenns")
                        }
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundStyle(t.ink)
                        .environment(\.layoutDirection, .leftToRight)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .overlay(t.shape().stroke(t.alt, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
                }
                .padding(16)
            }
            .background(t.card.ignoresSafeArea())
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("تم") { dismiss() }.tint(t.acc)
                }
            }
        }
        .environment(\.theme, t)
        .onAppear { voices = Array(Speaker.arabicVoices.prefix(6)) }
    }

    private func label(_ s: String, _ t: Theme) -> some View {
        Text(s).font(t.heavy(13)).foregroundStyle(t.sub)
    }

    private func action(_ s: String, _ t: Theme, _ run: @escaping () -> Void) -> some View {
        Button {
            Haptic.tap()
            run()
        } label: {
            Text(s).font(t.heavy(14)).foregroundStyle(t.ink)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(t.field, in: t.shape())
                .overlay(t.shape().stroke(t.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct DqView: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game
    @State private var input = ""
    @State private var resultA = ""
    @State private var resultB = ""
    @State private var rest: [String] = []
    @FocusState private var focused: Bool
    let onDone: () -> Void

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
    }

    private var hasResult: Bool { !resultA.isEmpty }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    TextField("اكتب اسم…", text: $input)
                        .font(t.body(16))
                        .focused($focused)
                        .submitLabel(.next)
                        .onSubmit(add)
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(t.field, in: t.shape())
                        .overlay(t.shape().stroke(t.acc, lineWidth: 1.5))
                    Button(action: add) {
                        Text("أضف").font(t.heavy(15)).padding(.horizontal, 20).frame(height: 48)
                            .foregroundStyle(t.altInk).background(t.alt, in: t.shape())
                    }
                    .buttonStyle(.plain)
                }

                if !game.names.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(Array(game.names.enumerated()), id: \.offset) { item in
                            Button {
                                Haptic.tap()
                                if item.offset < game.names.count { game.names.remove(at: item.offset) }
                                clear()
                            } label: {
                                HStack(spacing: 6) {
                                    Text(item.element)
                                    Image(systemName: "xmark").font(.system(size: 10, weight: .bold)).opacity(0.6)
                                }
                                .font(t.heavy(14))
                                .foregroundStyle(t.ink)
                                .padding(.horizontal, 12)
                                .frame(height: 36)
                                .background(t.field, in: t.shape())
                                .overlay(t.shape().stroke(t.line, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("احذف \(item.element)")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text(hint).font(t.body(12)).foregroundStyle(t.sub)

                Button {
                    guard let r = game.draw() else { return }
                    Haptic.record()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        resultA = r.a
                        resultB = r.b
                        rest = r.rest
                    }
                } label: {
                    Text(hasResult ? "دقها مرة ثانية 🎲" : "دق الولد 🎲")
                        .font(t.head(22))
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .foregroundStyle(game.names.count >= 4 ? t.accInk : t.sub)
                        .background(game.names.count >= 4 ? t.acc : t.line, in: t.shape())
                }
                .buttonStyle(.plain)
                .disabled(game.names.count < 4)

                if hasResult {
                    HStack(spacing: 8) {
                        teamCard("لنا", resultA, bg: t.acc, fg: t.accInk)
                        teamCard("لهم", resultB, bg: t.alt, fg: t.altInk)
                    }
                    .transition(.scale.combined(with: .opacity))
                    if !rest.isEmpty {
                        Text("ينتظرون: \(rest.joined(separator: "، "))")
                            .font(t.body(13)).foregroundStyle(t.sub)
                    }
                    Button {
                        game.teamUs = resultA
                        game.teamThem = resultB
                        Haptic.win()
                        onDone()
                    } label: {
                        HStack {
                            Text("اعتمد الفرق").font(t.head(20))
                            Spacer()
                            Image(systemName: "checkmark").font(.system(size: 15, weight: .bold))
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 54)
                        .foregroundStyle(t.accInk)
                        .background(t.acc, in: t.shape())
                    }
                    .buttonStyle(.plain)
                }

                if !game.teamUs.isEmpty {
                    Button("مسح أسماء الفرق من الشاشة") {
                        game.teamUs = ""
                        game.teamThem = ""
                    }
                    .font(t.body(13))
                    .tint(t.sub)
                }
            }
            .padding(16)
        }
        .background(t.card.ignoresSafeArea())
        .navigationTitle("دق الولد")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if game.names.isEmpty { focused = true } }
    }

    private var hint: String {
        let n = game.names.count
        return n < 4 ? "\(AR.n(n)) أسماء · يحتاج \(AR.n(4 - n)) بعد" : "\(AR.n(n)) أسماء · جاهزين"
    }

    private func add() {
        game.addName(input)
        input = ""
        focused = true
        clear()
    }

    private func clear() {
        resultA = ""
        resultB = ""
        rest = []
    }

    private func teamCard(_ title: String, _ names: String, bg: Color, fg: Color) -> some View {
        VStack(spacing: 4) {
            Text(title).font(t.heavy(12)).opacity(0.85)
            Text(names).font(t.heavy(17)).multilineTextAlignment(.center)
        }
        .foregroundStyle(fg)
        .frame(maxWidth: .infinity, minHeight: 74)
        .padding(8)
        .background(bg, in: t.shape())
    }
}
