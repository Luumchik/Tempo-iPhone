import SwiftUI

/// Приложение из демо-набора. На iPhone Tempo не может читать время в чужих приложениях,
/// поэтому для проверки оформления используются сгенерированные данные.
struct DemoApp: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let tint: Color
    let category: Category
    let base: Double          // минут в день в среднем
}

struct AppStat: Identifiable {
    let app: DemoApp
    let secs: Double
    var id: String { app.id }
}

struct CatSlice: Identifiable {
    let cat: Category
    let secs: Double
    var id: String { cat.rawValue }
}

struct HourPoint: Identifiable {
    let hour: Int
    let kind: Productivity
    let minutes: Double
    var id: String { "\(hour)-\(kind.rawValue)" }
}

struct DayPoint: Identifiable {
    let day: Date
    let kind: Productivity
    let hours: Double
    var id: String { "\(day.timeIntervalSince1970)-\(kind.rawValue)" }
}

final class PhoneStore: ObservableObject {
    static let catalog: [DemoApp] = [
        DemoApp(id: "telegram", name: "Telegram", symbol: "paperplane.fill", tint: Color(red: 0.16, green: 0.62, blue: 0.90), category: .communication, base: 60),
        DemoApp(id: "messages", name: "Messages", symbol: "message.fill", tint: .green, category: .communication, base: 18),
        DemoApp(id: "mail", name: "Mail", symbol: "envelope.fill", tint: .blue, category: .communication, base: 14),
        DemoApp(id: "safari", name: "Safari", symbol: "safari.fill", tint: .cyan, category: .browsing, base: 42),
        DemoApp(id: "notes", name: "Notes", symbol: "note.text", tint: .yellow, category: .work, base: 28),
        DemoApp(id: "notion", name: "Notion", symbol: "doc.text.fill", tint: .gray, category: .work, base: 36),
        DemoApp(id: "books", name: "Books", symbol: "book.fill", tint: .orange, category: .study, base: 20),
        DemoApp(id: "duolingo", name: "Duolingo", symbol: "character.book.closed.fill", tint: Color(red: 0.35, green: 0.75, blue: 0.20), category: .study, base: 12),
        DemoApp(id: "procreate", name: "Procreate", symbol: "paintbrush.pointed.fill", tint: .indigo, category: .creative, base: 30),
        DemoApp(id: "photos", name: "Photos", symbol: "photo.fill", tint: .pink, category: .creative, base: 8),
        DemoApp(id: "youtube", name: "YouTube", symbol: "play.rectangle.fill", tint: .red, category: .entertainment, base: 62),
        DemoApp(id: "instagram", name: "Instagram", symbol: "camera.fill", tint: Theme.pink, category: .entertainment, base: 48),
        DemoApp(id: "tiktok", name: "TikTok", symbol: "play.circle.fill", tint: .black, category: .entertainment, base: 30),
        DemoApp(id: "spotify", name: "Spotify", symbol: "music.note", tint: .green, category: .entertainment, base: 26),
        DemoApp(id: "maps", name: "Maps", symbol: "map.fill", tint: .mint, category: .other, base: 6),
        DemoApp(id: "settings", name: "Settings", symbol: "gearshape.fill", tint: .gray, category: .system, base: 3),
    ]

    @Published var overrides: [String: Category] = [:]
    @Published var focusEnd: Date?
    @Published var blocked: [String] = ["instagram", "tiktok", "youtube"]
    @Published var blockedToday = 7
    @Published var blockAlways = false
    @Published var blockDistracting = true
    @Published var goalMinutes: Int {
        didSet { UserDefaults.standard.set(goalMinutes, forKey: "goalMinutes") }
    }

    /// Сколько раз телефон разблокировали сегодня (демо).
    let pickups = 58

    private var endTimer: Timer?

    init() {
        let saved = UserDefaults.standard.integer(forKey: "goalMinutes")
        goalMinutes = saved == 0 ? 90 : saved
    }

    // MARK: Демо-данные

    private func noise(_ a: Int, _ b: Int) -> Double {
        let x = sin(Double(a) * 12.9898 + Double(b) * 78.233) * 43758.5453
        return x - floor(x)
    }

    /// Секунд в приложении с номером i за день d (0 — сегодня).
    private func secs(_ i: Int, _ d: Int) -> Double {
        let base = Self.catalog[i].base * 60 * 0.75
        let factor = d == 0 ? 0.5 + 0.4 * noise(i, 0) : 0.55 + 0.9 * noise(i, d)
        return base * factor
    }

    func app(_ id: String) -> DemoApp? { Self.catalog.first { $0.id == id } }
    func name(_ id: String) -> String { app(id)?.name ?? id }

    func category(_ a: DemoApp) -> Category { overrides[a.id] ?? a.category }
    func setCategory(_ a: DemoApp, _ c: Category) { overrides[a.id] = c }

    func apps(_ days: Int) -> [AppStat] {
        var list: [AppStat] = []
        for (i, a) in Self.catalog.enumerated() {
            var sum = 0.0
            for d in 0..<days { sum += secs(i, d) }
            list.append(AppStat(app: a, secs: sum))
        }
        return list.sorted { $0.secs > $1.secs }
    }

    func categories(_ days: Int) -> [CatSlice] {
        var sums: [Category: Double] = [:]
        for s in apps(days) { sums[category(s.app), default: 0] += s.secs }
        return sums.map { CatSlice(cat: $0.key, secs: $0.value) }.sorted { $0.secs > $1.secs }
    }

    var total: Double { apps(1).reduce(0) { $0 + $1.secs } }

    var productiveToday: Double {
        apps(1).filter { category($0.app).kind == .productive }.reduce(0) { $0 + $1.secs }
    }

    func streak() -> Int {
        let goal = Double(goalMinutes * 60)
        var n = 0
        for d in 1...30 {
            var prod = 0.0
            for (i, a) in Self.catalog.enumerated() where category(a).kind == .productive { prod += secs(i, d) }
            if prod >= goal { n += 1 } else { break }
        }
        return n
    }

    func hourPoints() -> [HourPoint] {
        let weights: [Double] = [0.1, 0, 0, 0, 0, 0, 0.1, 0.5, 0.8, 0.6, 0.5, 0.6,
                                 0.9, 0.7, 0.5, 0.6, 0.7, 0.8, 1.0, 1.1, 0.9, 0.7, 0.4, 0.1]
        var raw: [(hour: Int, kind: Productivity, minutes: Double)] = []
        var sum = 0.0
        for h in 0..<24 where weights[h] > 0 {
            let m = weights[h] * (16 + 22 * noise(h, 99))
            let p = 0.25 + 0.4 * noise(h, 7)
            let n = 0.30
            let parts: [Double] = [m * p, m * n, m * (1 - p - n)]
            for k in Productivity.allCases {
                raw.append((h, k, parts[k.rawValue]))
                sum += parts[k.rawValue]
            }
        }
        let scale = sum > 0 ? (total / 60) / sum : 1
        return raw.map { HourPoint(hour: $0.hour, kind: $0.kind, minutes: $0.minutes * scale) }
    }

    func series(_ days: Int) -> [DayPoint] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var out: [DayPoint] = []
        for d in stride(from: days - 1, through: 0, by: -1) {
            let day = cal.date(byAdding: .day, value: -d, to: today) ?? today
            var sums: [Productivity: Double] = [:]
            for (i, a) in Self.catalog.enumerated() { sums[category(a).kind, default: 0] += secs(i, d) }
            for k in Productivity.allCases {
                out.append(DayPoint(day: day, kind: k, hours: (sums[k] ?? 0) / 3600))
            }
        }
        return out
    }

    // MARK: Фокус

    func startFocus(_ minutes: Int) {
        endTimer?.invalidate()
        let secs = Double(minutes) * 60
        focusEnd = Date().addingTimeInterval(secs)
        endTimer = Timer.scheduledTimer(withTimeInterval: secs, repeats: false) { [weak self] _ in
            self?.stopFocus()
        }
    }

    func stopFocus() {
        endTimer?.invalidate()
        endTimer = nil
        focusEnd = nil
    }

    func addBlocked(_ id: String) { if !blocked.contains(id) { blocked.append(id) } }
    func removeBlocked(_ id: String) { blocked.removeAll { $0 == id } }

    /// Отвлекающие приложения за 7 дней, которых ещё нет в списке блокировки.
    func suggestions() -> [AppStat] {
        Array(apps(7).filter { category($0.app).kind == .distracting && !blocked.contains($0.id) }.prefix(3))
    }
}
