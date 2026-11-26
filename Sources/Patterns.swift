// بلوت — © 0xF8D & Voidenns
// نقوش السدو والزخارف

import SwiftUI

/// مثلثات متتالية (شريط سدو)
struct ZigzagStrip: View {
    var size: CGFloat = 12
    var fg: Color
    var bg: Color

    var body: some View {
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(bg))
            var x: CGFloat = 0
            while x < sz.width {
                var p = Path()
                p.move(to: CGPoint(x: x, y: sz.height))
                p.addLine(to: CGPoint(x: x + size / 2, y: 0))
                p.addLine(to: CGPoint(x: x + size, y: sz.height))
                p.closeSubpath()
                ctx.fill(p, with: .color(fg))
                x += size
            }
        }
        .frame(height: size)
        .accessibilityHidden(true)
    }
}

/// نقاط على خلفية
struct DotsStrip: View {
    var height: CGFloat = 8
    var dot: Color
    var bg: Color

    var body: some View {
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(bg))
            var x: CGFloat = 5
            while x < sz.width {
                ctx.fill(Path(ellipseIn: CGRect(x: x - 1.6, y: sz.height / 2 - 1.6, width: 3.2, height: 3.2)), with: .color(dot))
                x += 10
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// معيّنات متناوبة
struct DiamondStrip: View {
    var size: CGFloat = 14
    var a: Color
    var b: Color
    var bg: Color

    var body: some View {
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(bg))
            var x: CGFloat = 0
            var i = 0
            while x < sz.width {
                var p = Path()
                p.move(to: CGPoint(x: x + size / 2, y: 0))
                p.addLine(to: CGPoint(x: x + size, y: size / 2))
                p.addLine(to: CGPoint(x: x + size / 2, y: size))
                p.addLine(to: CGPoint(x: x, y: size / 2))
                p.closeSubpath()
                ctx.fill(p, with: .color(i % 2 == 0 ? a : b))
                x += size
                i += 1
            }
        }
        .frame(height: size)
        .accessibilityHidden(true)
    }
}

/// نسيج عمودي يفصل بين الفريقين
struct VerticalWeave: View {
    var width: CGFloat = 10
    var fg: Color
    var bg: Color

    var body: some View {
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(bg))
            var y: CGFloat = 0
            while y < sz.height {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: y))
                p.addLine(to: CGPoint(x: sz.width, y: y + width / 2))
                p.addLine(to: CGPoint(x: 0, y: y + width))
                p.closeSubpath()
                ctx.fill(p, with: .color(fg))
                y += width
            }
        }
        .frame(width: width)
        .accessibilityHidden(true)
    }
}

/// حبات هيل
struct PodsStrip: View {
    var body: some View {
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(Color(hex: 0x3B2416)))
            var x: CGFloat = 3
            while x < sz.width {
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: sz.height / 2 - 3.5, width: 12, height: 7)),
                         with: .color(Color(hex: 0x6F7D45)))
                x += 18
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

/// خط ذهبي يتلاشى من الطرفين
struct GoldRule: View {
    var color: Color = Color(hex: 0xA8823A)
    var body: some View {
        LinearGradient(colors: [color.opacity(0), color, color.opacity(0)], startPoint: .leading, endPoint: .trailing)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

struct DiamondShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        p.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.midY))
        p.closeSubpath()
        return p
    }
}

/// نقشة الخلفية لكل ثيم
struct BackgroundPattern: View {
    let kind: ThemeKind

    var body: some View {
        let t = Theme.of(kind)
        Canvas { ctx, sz in
            ctx.fill(Path(CGRect(origin: .zero, size: sz)), with: .color(t.bg))
            switch kind {
            case .lux:
                let c = Color(hex: 0xA8823A).opacity(0.07)
                var y: CGFloat = 0
                var row = 0
                while y < sz.height {
                    var x: CGFloat = row % 2 == 0 ? 0 : 11
                    while x < sz.width {
                        ctx.fill(DiamondShape().path(in: CGRect(x: x, y: y, width: 11, height: 11)), with: .color(c))
                        x += 22
                    }
                    y += 11
                    row += 1
                }
            case .sadu:
                let c = Color(hex: 0x7E1F1A).opacity(0.045)
                var y: CGFloat = 0
                while y < sz.height {
                    ctx.fill(Path(CGRect(x: 0, y: y, width: sz.width, height: 1)), with: .color(c))
                    y += 4
                }
            case .qahwa:
                let c = Color(hex: 0x3B2416).opacity(0.06)
                var y: CGFloat = 0
                while y < sz.height {
                    var x: CGFloat = 0
                    while x < sz.width {
                        ctx.fill(Path(ellipseIn: CGRect(x: x + 5, y: y + 7, width: 10, height: 6)), with: .color(c))
                        ctx.fill(Path(ellipseIn: CGRect(x: x + 19, y: y + 19, width: 10, height: 6)), with: .color(c))
                        x += 28
                    }
                    y += 28
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// شعار بلوت: معيّن السدو وحرف الباء
struct BalootMark: View {
    let kind: ThemeKind
    var size: CGFloat = 42

    var body: some View {
        let t = Theme.of(kind)
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(t.logoBg)
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .stroke(t.logoFrame, lineWidth: 1)
            Rectangle()
                .stroke(t.logoFrame, lineWidth: max(1, size * 0.035))
                .frame(width: size * 0.62, height: size * 0.62)
                .rotationEffect(.degrees(45))
            Text("ب")
                .font(.custom(FontName.reem, size: size * 0.46))
                .foregroundStyle(t.logoText)
                .offset(y: -size * 0.03)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
        .accessibilityHidden(true)
    }
}
