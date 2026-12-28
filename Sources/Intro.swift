// بلوت — © 0xF8D & Voidenns
// انترو الدخول: المعيّن يترسم، وبعدها «بلوت» تطلع بلمعة ذهبية (ثانيتين، وتقدر تتخطاه بضغطة)

import SwiftUI

struct IntroView: View {
    let kind: ThemeKind
    var onDone: () -> Void

    @State private var frame: CGFloat = 0
    @State private var word = false
    @State private var rule = false
    @State private var shine: CGFloat = -0.8
    @State private var finished = false

    var body: some View {
        let t = Theme.of(kind)
        let gold = LinearGradient(colors: [t.logoText, t.logoFrame], startPoint: .top, endPoint: .bottom)
        let title = Text("شيريا").font(.custom(t.headFont, size: 84)).lineLimit(1).minimumScaleFactor(0.5)

        ZStack {
            t.logoBg.ignoresSafeArea()
            RadialGradient(colors: [t.logoFrame.opacity(0.22), .clear],
                           center: .center, startRadius: 10, endRadius: 340)
                .ignoresSafeArea()
                .opacity(word ? 1 : 0)

            // شريط سدو فوق وتحت
            VStack(spacing: 0) {
                ZigzagStrip(size: 14, fg: t.logoFrame, bg: .clear)
                    .rotationEffect(.degrees(180))
                Spacer()
                ZigzagStrip(size: 14, fg: t.logoFrame, bg: .clear)
            }
            .ignoresSafeArea()
            .opacity(0.9)

            ZStack {
                DiamondShape()
                    .trim(from: 0, to: frame)
                    .stroke(t.logoFrame, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 250, height: 250)
                DiamondShape()
                    .trim(from: 0, to: frame)
                    .stroke(t.logoFrame.opacity(0.45), style: StrokeStyle(lineWidth: 1, lineCap: .round))
                    .frame(width: 218, height: 218)
                DiamondShape()
                    .fill(t.logoFrame)
                    .frame(width: 12, height: 12)
                    .offset(y: -150)
                    .opacity(word ? 1 : 0)
                DiamondShape()
                    .fill(t.logoFrame)
                    .frame(width: 12, height: 12)
                    .offset(y: 150)
                    .opacity(word ? 1 : 0)

                VStack(spacing: 12) {
                    title
                        .foregroundStyle(gold)
                        .overlay(
                            GeometryReader { g in
                                LinearGradient(colors: [.clear, .white.opacity(0.75), .clear],
                                               startPoint: .leading, endPoint: .trailing)
                                    .frame(width: g.size.width * 0.45)
                                    .offset(x: shine * g.size.width)
                            }
                            .mask(title)
                        )
                        .shadow(color: t.logoFrame.opacity(0.45), radius: 14)

                    GoldRule(color: t.logoFrame)
                        .frame(width: rule ? 150 : 0)

                    Text("الصكّة على ١٥٢")
                        .font(.custom(FontName.tajawal, size: 15))
                        .foregroundStyle(t.logoText.opacity(0.75))
                        .opacity(rule ? 1 : 0)
                }
                .scaleEffect(word ? 1 : 0.86)
                .opacity(word ? 1 : 0)
            }

            VStack {
                Spacer()
                Text("0xF8D · Voidenns")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(t.logoText.opacity(0.45))
                    .environment(\.layoutDirection, .leftToRight)
                    .padding(.bottom, 46)
                    .opacity(rule ? 1 : 0)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { finish() }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9)) { frame = 1 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.78).delay(0.35)) { word = true }
            withAnimation(.easeOut(duration: 0.6).delay(0.8)) { rule = true }
            withAnimation(.easeInOut(duration: 0.9).delay(0.95)) { shine = 1.3 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { Haptic.tap() }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { finish() }
        }
        .accessibilityLabel("شيريا")
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        onDone()
    }
}
