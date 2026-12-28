// بلوت — © 0xF8D & Voidenns
// منطق الحساب

import SwiftUI

enum Mode: String, Codable { case sun, hokm }
enum Team: String, Codable { case us, them }

enum Proj: String, Codable, CaseIterable, Identifiable {
    case sira, fifty, hund, four, baloot, kab
    var id: String { rawValue }

    var label: String {
        switch self {
        case .sira: return "سرا"
        case .fifty: return "خمسين"
        case .hund: return "مية"
        case .four: return "٤٠٠"
        case .baloot: return "بلوت"
        case .kab: return "كبوت"
        }
    }

    func value(_ m: Mode) -> Int {
        switch (self, m) {
        case (.sira, .sun): return 4
        case (.sira, .hokm): return 2
        case (.fifty, .sun): return 10
        case (.fifty, .hokm): return 5
        case (.hund, .sun): return 20
        case (.hund, .hokm): return 10
        case (.four, .sun): return 40
        case (.baloot, .hokm): return 2
        default: return 0
        }
    }

    static func available(_ m: Mode) -> [Proj] {
        m == .sun ? [.sira, .fifty, .hund, .four, .kab] : [.sira, .fifty, .hund, .baloot, .kab]
    }
}

struct ProjEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var proj: Proj
    var team: Team
}

enum Mult: Int, Codable, CaseIterable, Identifiable {
    case normal = 1, double = 2, triple = 3, four = 4, qahwa = 99
    var id: Int { rawValue }
    var label: String {
        switch self {
        case .normal: return "عادي"
        case .double: return "دبل"
        case .triple: return "ثري"
        case .four: return "فور"
        case .qahwa: return "قهوة"
        }
    }
}

struct Round: Codable, Identifiable, Equatable {
    var id = UUID()
    var us: Int
    var them: Int
    var note: String
    var secs: Int? = nil   // مدة الكبّة بالثواني
}

/// صكّة سابقة محفوظة (صكاتي السابقة)
struct ArchivedGame: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var teamUs: String
    var teamThem: String
    var usTotal: Int
    var themTotal: Int
    var winner: String   // "us" / "them" / "" (ما خلصت)
    var rounds: [Round]
}

final class Game: ObservableObject {
    static let shared = Game()
    static let target = 152

    @Published var rounds: [Round] = [] { didSet { save() } }
    /// صكاتي السابقة (مخزّنة محلياً)
    @Published var archived: [ArchivedGame] = [] { didSet { saveArchive() } }
    @Published var teamUs: String = "" { didSet { save() } }
    @Published var teamThem: String = "" { didSet { save() } }
    @Published var names: [String] = [] { didSet { save() } }

    @Published var mode: Mode = .sun
    @Published var buyer: Team = .us
    @Published var abnat: String = ""
    @Published var projs: [ProjEntry] = []
    @Published var asking: Proj? = nil
    @Published var mult: Mult = .normal
    @Published var stampClosed = false

    /// الوضع السريع (نشرة يدوية): تدخل نقاط لنا/لهم مباشرة بدون أبناط
    @Published var simple = false { didSet { save() } }
    @Published var manualUs = ""
    @Published var manualThem = ""

    /// توقيت الكبّة الحالية — يبدأ ويصفّر مع كل تسجيل
    @Published var roundStart = Date()

    private var loading = false

    init() { load() }

    var usTotal: Int { rounds.reduce(0) { $0 + $1.us } }
    var themTotal: Int { rounds.reduce(0) { $0 + $1.them } }
    var isOver: Bool { usTotal >= Game.target || themTotal >= Game.target }
    var winner: Team? { isOver ? (usTotal >= themTotal ? .us : .them) : nil }
    var totalAbnat: Int { mode == .sun ? 130 : 162 }

    var abnatValue: Int { min(totalAbnat, max(0, Int(abnat) ?? 0)) }
    var kabTeam: Team? { projs.first(where: { $0.proj == .kab })?.team }
    var canRecord: Bool { simple ? (!manualUs.isEmpty || !manualThem.isEmpty) : (!abnat.isEmpty || kabTeam != nil) }

    /// ينظّف رقم (عربي→إنجليزي، ٣ خانات)
    static func cleanDigits(_ s: String) -> String {
        let map: [Character: Character] = ["٠": "0", "١": "1", "٢": "2", "٣": "3", "٤": "4",
                                           "٥": "5", "٦": "6", "٧": "7", "٨": "8", "٩": "9"]
        return String(s.compactMap { c -> Character? in
            if let m = map[c] { return m }
            return c.isASCII && c.isNumber ? c : nil
        }.prefix(3))
    }
    func setManualUs(_ s: String) { let d = Self.cleanDigits(s); if d != manualUs { manualUs = d } }
    func setManualThem(_ s: String) { let d = Self.cleanDigits(s); if d != manualThem { manualThem = d } }

    func setMode(_ m: Mode) {
        mode = m
        projs = []
        asking = nil
    }

    /// زر المضاعفة الدوّار: دبل ← ثري ← فور ← قهوة ← (يرجع) دبل. وزر «عادي» لحاله يرجّعها.
    func cycleMult() {
        switch mult {
        case .normal: mult = .double
        case .double: mult = .triple
        case .triple: mult = .four
        case .four:   mult = .qahwa
        case .qahwa:  mult = .double
        }
    }

    /// أول فريق ياخذ مشروع بالجولة، والباقي له تلقائي (إلا البلوت والكبوت: لصاحبها دايما)
    var projTeam: Team? {
        projs.first { $0.proj != .baloot && $0.proj != .kab }?.team
    }

    /// ضغطت مشروع: لو الفريق محدد ينضاف له على طول، وإلا يسأل «لمين؟»
    func tapProject(_ p: Proj) {
        if p != .baloot && p != .kab, let t = projTeam {
            asking = p
            addProject(t)
        } else {
            asking = p
        }
    }

    func addProject(_ team: Team) {
        guard let p = asking else { return }
        if p == .kab { projs.removeAll { $0.proj == .kab } }
        projs.append(ProjEntry(proj: p, team: team))
        asking = nil
    }

    func removeProject(_ e: ProjEntry) {
        projs.removeAll { $0.id == e.id }
    }

    /// يحوّل الأرقام العربية للإنجليزية ويقص لثلاث خانات
    func setAbnat(_ s: String) {
        let map: [Character: Character] = ["٠": "0", "١": "1", "٢": "2", "٣": "3", "٤": "4",
                                           "٥": "5", "٦": "6", "٧": "7", "٨": "8", "٩": "9"]
        let digits = String(s.compactMap { c -> Character? in
            if let m = map[c] { return m }
            return c.isASCII && c.isNumber ? c : nil
        }.prefix(3))
        if digits != abnat { abnat = digits }
    }

    func preview() -> (us: Int, them: Int) {
        if simple { return (Int(manualUs) ?? 0, Int(manualThem) ?? 0) }
        let sun = mode == .sun
        let full = sun ? 26 : 16
        var pu = 0, pt = 0
        for e in projs where e.proj != .kab {
            if e.team == .us { pu += e.proj.value(mode) } else { pt += e.proj.value(mode) }
        }
        var us = 0, them = 0
        if let k = kabTeam {
            let v = (sun ? 44 : 25) + pu + pt
            if k == .us { us = v } else { them = v }
        } else {
            let a = abnatValue
            us = sun ? Int((Double(a) / 10).rounded()) * 2 : Int((Double(a) / 10).rounded())
            us = min(us, full)
            them = full - us
            us += pu
            them += pt
            if buyer == .us && us < them { them += us; us = 0 }
            else if buyer == .them && them < us { us += them; them = 0 }
        }
        switch mult {
        case .normal: break
        case .qahwa:
            if us >= them { us = Game.target; them = 0 } else { them = Game.target; us = 0 }
        default:
            // الأبناط تتضاعف كامل (×٢/×٣/×٤)، لكن المشاريع سقفها ×٢ حتى مع ثري وفور
            let proj = pu + pt
            let base = (us + them) - proj
            let t = base * mult.rawValue + proj * min(mult.rawValue, 2)
            if us >= them { us = t; them = 0 } else { them = t; us = 0 }
        }
        return (us, them)
    }

    func note() -> String {
        if simple { return "نشرة" }
        var parts = [mode == .sun ? "صن" : "حكم"]
        for e in projs { parts.append("\(e.proj.label) \(e.team == .us ? "لنا" : "لهم")") }
        if mult != .normal { parts.append(mult.label) }
        return parts.joined(separator: " · ")
    }

    @discardableResult
    func record() -> Bool {
        guard canRecord else { return false }
        let r = preview()
        let secs = max(0, Int(Date().timeIntervalSince(roundStart)))
        rounds.append(Round(us: r.us, them: r.them, note: note(), secs: secs))
        abnat = ""
        manualUs = ""
        manualThem = ""
        projs = []
        asking = nil
        mult = .normal
        stampClosed = false
        roundStart = Date()
        pushLive()
        return true
    }

    func undo() {
        guard !rounds.isEmpty else { return }
        rounds.removeLast()
        stampClosed = false
        pushLive()
    }

    func reset() {
        archiveCurrent()
        rounds = []
        abnat = ""
        projs = []
        asking = nil
        mult = .normal
        stampClosed = false
        roundStart = Date()
        pushLive()
    }

    /// يحفظ الصكّة الحالية في «صكاتي السابقة» (لو فيها جولات)
    func archiveCurrent() {
        guard !rounds.isEmpty else { return }
        let g = ArchivedGame(date: Date(),
                             teamUs: teamUs, teamThem: teamThem,
                             usTotal: usTotal, themTotal: themTotal,
                             winner: isOver ? (winner == .them ? "them" : "us") : "",
                             rounds: rounds)
        archived.insert(g, at: 0)
        if archived.count > 100 { archived = Array(archived.prefix(100)) }
    }

    func deleteArchived(_ id: UUID) { archived.removeAll { $0.id == id } }

    // MARK: - المشاركة (بث مباشر للنشرة على الموقع)

    @Published var isSharing = false { didSet { save() } }
    @Published var shareCode = "" { didSet { save() } }

    /// سرّ الكتابة لهذا الجهاز (محد يعدّل صكّتك بدونه). عام القراءة بالكود بس.
    private var shareSecret: String {
        if let s = UserDefaults.standard.string(forKey: "baloot.share.secret") { return s }
        let s = UUID().uuidString
        UserDefaults.standard.set(s, forKey: "baloot.share.secret")
        return s
    }

    private func randomCode() -> String {
        let a = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<8).map { _ in a.randomElement()! })
    }

    /// يبدأ البث ويرجّع الكود
    @discardableResult
    func startShare() -> String {
        if shareCode.isEmpty { shareCode = randomCode() }
        isSharing = true
        pushLive()
        return shareCode
    }

    func stopShare() {
        if BalootCloud.configured, !shareCode.isEmpty {
            BalootCloud.push(code: shareCode, secret: shareSecret, state: ["closed": true])
        }
        isSharing = false
    }

    /// رابط جديد: يبطّل الرابط القديم (يصير غير صالح للمشاهدين) ويولّد كود جديد
    func newShareLink() {
        if BalootCloud.configured, !shareCode.isEmpty {
            BalootCloud.push(code: shareCode, secret: shareSecret, state: ["invalid": true])
        }
        shareCode = ""
        startShare()
    }

    /// رابط المشاهدة (على موقعك)
    var shareLink: String { BalootCloud.liveBase + "?c=" + shareCode }

    private func liveState() -> [String: Any] {
        [
            "teamUs": teamUs, "teamThem": teamThem,
            "us": usTotal, "them": themTotal,
            "target": Game.target, "over": isOver,
            "winner": winner == .us ? "us" : (winner == .them ? "them" : ""),
            "roundStart": Int(roundStart.timeIntervalSince1970 * 1000),
            "rounds": rounds.map { ["note": $0.note, "us": $0.us, "them": $0.them, "secs": $0.secs ?? 0] }
        ]
    }

    func pushLive() {
        guard isSharing, !shareCode.isEmpty, BalootCloud.configured else { return }
        BalootCloud.push(code: shareCode, secret: shareSecret, state: liveState())
    }

    // MARK: دق الولد

    func addName(_ raw: String) {
        let n = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        names.append(String(n.prefix(20)))
    }

    func draw() -> (a: String, b: String, rest: [String])? {
        guard names.count >= 4 else { return nil }
        let s = names.shuffled()
        return ("\(s[0]) و \(s[1])", "\(s[2]) و \(s[3])", Array(s.dropFirst(4)))
    }

    // MARK: الحفظ

    private struct Saved: Codable {
        var rounds: [Round]
        var teamUs: String
        var teamThem: String
        var names: [String]
        var isSharing: Bool? = false
        var shareCode: String? = ""
        var simple: Bool? = false
    }

    private let key = "baloot.game.v1"
    private let archiveKey = "baloot.archive.v1"

    private func saveArchive() {
        guard !loading else { return }
        if let d = try? JSONEncoder().encode(archived) { UserDefaults.standard.set(d, forKey: archiveKey) }
    }

    private func save() {
        guard !loading else { return }
        let s = Saved(rounds: rounds, teamUs: teamUs, teamThem: teamThem, names: names,
                      isSharing: isSharing, shareCode: shareCode, simple: simple)
        if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: key) }
        // لقطة النتيجة لسيري (كم النشرة؟)
        let u = UserDefaults.standard
        u.set(usTotal, forKey: "score.us")
        u.set(themTotal, forKey: "score.them")
        u.set(teamUs, forKey: "score.usName")
        u.set(teamThem, forKey: "score.themName")
    }

    private func load() {
        loading = true
        defer { loading = false }
        if let ad = UserDefaults.standard.data(forKey: archiveKey),
           let a = try? JSONDecoder().decode([ArchivedGame].self, from: ad) { archived = a }
        guard let d = UserDefaults.standard.data(forKey: key),
              let s = try? JSONDecoder().decode(Saved.self, from: d) else { return }
        rounds = s.rounds
        teamUs = s.teamUs
        teamThem = s.teamThem
        names = s.names
        isSharing = s.isSharing ?? false
        shareCode = s.shareCode ?? ""
        simple = s.simple ?? false
    }
}
