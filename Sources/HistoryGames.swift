// بلوت — © 0xF8D & Voidenns
// صكاتي السابقة: قائمة الصكات المحفوظة وتفاصيل كل صكّة

import SwiftUI

struct HistoryGamesView: View {
    @Environment(\.theme) private var t
    @EnvironmentObject var game: Game

    private func dateStr(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateFormat = "d MMM · h:mm a"
        return f.string(from: d)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if game.archived.isEmpty {
                    Text("ما فيه صكات سابقة بعد.\nأول ما تبدأ صكّة جديدة، تنحفظ القديمة هنا تلقائياً.")
                        .font(t.body(14))
                        .foregroundStyle(t.sub)
                        .multilineTextAlignment(.center)
                        .padding(.top, 50)
                } else {
                    ForEach(game.archived) { g in
                        NavigationLink { ArchivedDetailView(g: g) } label: { row(g) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
        }
        .background(t.card.ignoresSafeArea())
        .navigationTitle("صكاتي السابقة")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ g: ArchivedGame) -> some View {
        let us = g.teamUs.isEmpty ? "لنا" : g.teamUs
        let them = g.teamThem.isEmpty ? "لهم" : g.teamThem
        let win = g.winner == "us" ? "فاز \(us)" : (g.winner == "them" ? "فاز \(them)" : "ما خلصت")
        return HStack(spacing: 12) {
            VStack(spacing: 1) {
                Text(AR.n(g.usTotal)).font(t.num(22)).foregroundStyle(t.acc)
                Text(AR.n(g.themTotal)).font(t.num(22)).foregroundStyle(t.ink)
            }
            .frame(width: 56)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(us) × \(them)").font(t.heavy(16)).foregroundStyle(t.ink).lineLimit(1)
                Text("\(win) · \(AR.n(g.rounds.count)) جولة · \(dateStr(g.date))")
                    .font(t.body(12)).foregroundStyle(t.sub).lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.forward").font(.system(size: 14, weight: .bold)).foregroundStyle(t.sub)
        }
        .padding(14)
        .background(t.field, in: t.shape())
        .overlay(t.shape().stroke(t.line, lineWidth: 1))
    }
}

struct ArchivedDetailView: View {
    @Environment(\.theme) private var t
    let g: ArchivedGame

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    scoreCol(g.teamUs.isEmpty ? "لنا" : g.teamUs, g.usTotal, t.acc)
                    scoreCol(g.teamThem.isEmpty ? "لهم" : g.teamThem, g.themTotal, t.ink)
                }
                if !g.winner.isEmpty {
                    let w = g.winner == "them" ? (g.teamThem.isEmpty ? "لهم" : g.teamThem) : (g.teamUs.isEmpty ? "لنا" : g.teamUs)
                    Text("انتهت الصكّة · فاز \(w)")
                        .font(t.heavy(15)).foregroundStyle(t.accInk)
                        .frame(maxWidth: .infinity).padding(10)
                        .background(t.acc, in: t.shape())
                }
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        Text("#").frame(width: 24, alignment: .leading)
                        Text("الجولة").frame(maxWidth: .infinity, alignment: .leading)
                        Text("لنا").frame(width: 50)
                        Text("لهم").frame(width: 50)
                    }
                    .font(t.heavy(13)).foregroundStyle(t.sub)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    ForEach(Array(g.rounds.enumerated()), id: \.element.id) { i, r in
                        HStack(spacing: 8) {
                            Text(AR.n(i + 1)).font(t.heavy(14)).foregroundStyle(t.sub).frame(width: 24, alignment: .leading)
                            Text(r.note).font(t.heavy(15)).foregroundStyle(t.ink)
                                .frame(maxWidth: .infinity, alignment: .leading).lineLimit(1).minimumScaleFactor(0.8)
                            Text(AR.n(r.us)).font(t.num(20)).foregroundStyle(t.acc).frame(width: 50)
                            Text(AR.n(r.them)).font(t.num(20)).foregroundStyle(t.ink).frame(width: 50)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            if i < g.rounds.count - 1 {
                                Rectangle().fill(t.line.opacity(0.6)).frame(height: 1).padding(.horizontal, 8)
                            }
                        }
                    }
                }
                .background(t.field, in: t.shape(true))
                .overlay(t.shape(true).stroke(t.line, lineWidth: 1))
            }
            .padding(16)
        }
        .background(t.card.ignoresSafeArea())
        .navigationTitle("تفاصيل الصكّة")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func scoreCol(_ name: String, _ v: Int, _ c: Color) -> some View {
        VStack(spacing: 2) {
            Text(name).font(t.heavy(14)).foregroundStyle(c).lineLimit(1)
            Text(AR.n(v)).font(t.num(46)).foregroundStyle(c)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(t.field, in: t.shape())
        .overlay(t.shape().stroke(t.line, lineWidth: 1))
    }
}
