// بلوت — © 0xF8D & Voidenns
// المشاركة: يدفع حالة الصكّة لـ Supabase، وصفحة الويب تقرأها وتعرض النشرة مباشرة.
// الرابط والمفتاح يُحقنون وقت البناء من GitHub Secrets (CloudSecrets.swift).

import Foundation

enum BalootCloud {
    /// رابط صفحة المشاهدة على موقعك (عدّله لو غيّرت المسار)
    static let liveBase = "https://0xf8d.com/shariya/live.html"

    static var configured: Bool { !CloudSecrets.url.isEmpty && !CloudSecrets.anonKey.isEmpty }

    private static func rpc(_ name: String, _ body: [String: Any]) async {
        guard configured, let u = URL(string: CloudSecrets.url + "/rest/v1/rpc/" + name) else { return }
        var r = URLRequest(url: u)
        r.httpMethod = "POST"
        r.timeoutInterval = 12
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        r.setValue(CloudSecrets.anonKey, forHTTPHeaderField: "apikey")
        r.setValue("Bearer " + CloudSecrets.anonKey, forHTTPHeaderField: "Authorization")
        r.httpBody = try? JSONSerialization.data(withJSONObject: body)
        _ = try? await URLSession.shared.data(for: r)
    }

    /// يدفع حالة الصكّة (الكتابة محميّة بالسرّ، القراءة بالكود فقط)
    static func push(code: String, secret: String, state: [String: Any]) {
        Task.detached {
            await rpc("baloot_push", ["p_code": code, "p_secret": secret, "p_state": state])
        }
    }
}
