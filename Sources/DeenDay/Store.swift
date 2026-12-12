import Foundation
import SwiftUI
import AppKit

struct Card: Codable { var box = 0; var due = "" }
struct Todo: Identifiable, Codable { var id = UUID(); var title: String; var done = false }
struct Note: Identifiable, Codable { var id = UUID(); var title = "New note"; var body = ""; var date = Cal.dayKey() }
struct AppState: Codable {
    var onboarded = false
    var name = ""
    var focus: [String] = []
    var done: [String: [String]] = [:]       // period key (day/week/month) -> completed habit ids
    var extraXP = 0
    var todos: [Todo] = []
    var notes: [Note] = []
    var text: [String: String] = [:]         // "niyyah-<day>", "reflect-<day>"
    var weekTheme: [String: String] = [:]
    var cards: [String: Card] = [:]
    var count: [String: Int] = [:]           // zikir taps by day
    var posted: [String: [String]] = [:]     // day -> platform ids posted
}
struct BadgeDef: Identifiable { let id: String; let title: String; let icon: String; let hint: String }

final class Store: ObservableObject {
    @Published var s = AppState() { didSet { save() } }
    let url: URL
    static let badges: [BadgeDef] = [
        BadgeDef(id: "first", title: "First Step", icon: "figure.walk", hint: "Earn your first XP"),
        BadgeDef(id: "s3", title: "3-Day Streak", icon: "flame", hint: "3 active days in a row"),
        BadgeDef(id: "s7", title: "7-Day Streak", icon: "flame.fill", hint: "7 active days in a row"),
        BadgeDef(id: "s30", title: "30-Day Streak", icon: "bolt.fill", hint: "30 active days in a row"),
        BadgeDef(id: "w4", title: "Steady Month", icon: "calendar", hint: "4-week streak"),
        BadgeDef(id: "five", title: "Five on Time", icon: "moon.stars.fill", hint: "Tick all 5 prayers in a day"),
        BadgeDef(id: "zikir", title: "Dhakir", icon: "circle.dashed", hint: "Zikir on 7 days"),
        BadgeDef(id: "quran", title: "Companion of Quran", icon: "book.fill", hint: "Quran on 10 days"),
        BadgeDef(id: "words", title: "Word Collector", icon: "textformat.abc", hint: "20 words in box 3+"),
        BadgeDef(id: "l5", title: "Level 5", icon: "star.fill", hint: "Reach level 5"),
        BadgeDef(id: "l10", title: "Level 10", icon: "crown", hint: "Reach level 10")]

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DeenDay")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent("state.json")
        if let d = try? Data(contentsOf: url) {
            if let v = try? JSONDecoder().decode(AppState.self, from: d) { s = v }
            else { try? d.write(to: dir.appendingPathComponent("state.corrupt.json")) }
        }
    }
    func save() { if let d = try? JSONEncoder().encode(s) { try? d.write(to: url, options: .atomic) } }

    // MARK: habits
    func isDone(_ id: String, _ key: String) -> Bool { s.done[key]?.contains(id) ?? false }
    func toggle(_ id: String, _ key: String) {
        var a = s.done[key] ?? []
        if let i = a.firstIndex(of: id) { a.remove(at: i) } else { a.append(id) }
        s.done[key] = a
    }
    func binding(_ id: String, _ key: String) -> Binding<Bool> { Binding(get: { self.isDone(id, key) }, set: { _ in self.toggle(id, key) }) }
    func textBinding(_ k: String) -> Binding<String> { Binding(get: { self.s.text[k] ?? "" }, set: { self.s.text[k] = $0 }) }
    func theme(for d: Date) -> WeekTheme {
        if let r = s.weekTheme[Cal.weekKey(d)], let t = WeekTheme(rawValue: r) { return t }
        return WeekTheme.allCases[Cal.weekNumber(d) % WeekTheme.allCases.count]
    }
    func tapZikir(_ n: Int = 1) {
        let k = Cal.dayKey(); s.count[k, default: 0] += n
        if s.count[k, default: 0] >= 100 && !isDone("zikir", k) { toggle("zikir", k) }
    }

    // MARK: xp / levels
    func xp(of id: String) -> Int { Content.xpTable[id] ?? (id.hasPrefix("goal-") ? 20 : 0) }
    var totalXP: Int { s.done.values.reduce(0) { $0 + $1.reduce(0) { $0 + xp(of: $1) } } + s.extraXP }
    var coins: Int { totalXP / 10 + earnedBadges.count * 5 }
    var level: Int { min(Int(sqrt(Double(totalXP) / 40.0)) + 1, 99) }
    func levelStart(_ l: Int) -> Int { (l - 1) * (l - 1) * 40 }
    var levelProgress: Double { Double(totalXP - levelStart(level)) / Double(levelStart(level + 1) - levelStart(level)) }
    var levelName: String { Content.levels[min((level - 1) / 3, Content.levels.count - 1)] }
    func energy(_ d: Date) -> Double {
        let n = (s.done[Cal.dayKey(d)] ?? []).filter { Content.dailyIDs.contains($0) }.count
        return Double(n) / Double(Content.daily.count)
    }

    // MARK: streaks (active day = 4+ daily habits)
    var activeDays: Set<String> { Set(s.done.filter { $0.key.count == 10 && $0.value.count >= 4 }.keys) }
    func streak(_ unit: Calendar.Component, need: Int, key: (Date) -> String) -> Int {
        var counts: [String: Int] = [:]
        for k in activeDays { if let d = Cal.date(k) { counts[key(d), default: 0] += 1 } }
        var d = Date(); var n = 0
        if (counts[key(d)] ?? 0) < need { d = Cal.cal.date(byAdding: unit, value: -1, to: d)! }
        while (counts[key(d)] ?? 0) >= need && n < 5000 { n += 1; d = Cal.cal.date(byAdding: unit, value: -1, to: d)! }
        return n
    }
    var dayStreak: Int { streak(.day, need: 1, key: { Cal.dayKey($0) }) }
    var weekStreak: Int { streak(.weekOfYear, need: 4, key: { Cal.weekKey($0) }) }      // 4+ active days in the week
    var monthStreak: Int { streak(.month, need: 15, key: { Cal.monthKey($0) }) }        // 15+ active days in the month
    var yearStreak: Int { streak(.year, need: 200, key: { Cal.yearKey($0) }) }          // 200+ active days in the year
    func daysWith(_ id: String) -> Int { s.done.filter { $0.key.count == 10 && $0.value.contains(id) }.count }
    var earnedBadges: [String] {
        let five = Set(["fajr", "dhuhr", "asr", "maghrib", "isha"])
        let words = s.cards.values.filter { $0.box >= 3 }.count
        let ds = dayStreak
        var r: [String] = []
        if totalXP > 0 { r.append("first") }
        if ds >= 3 { r.append("s3") }; if ds >= 7 { r.append("s7") }; if ds >= 30 { r.append("s30") }
        if weekStreak >= 4 { r.append("w4") }
        if s.done.contains(where: { $0.key.count == 10 && five.isSubset(of: Set($0.value)) }) { r.append("five") }
        if daysWith("zikir") >= 7 { r.append("zikir") }
        if daysWith("quran") >= 10 { r.append("quran") }
        if words >= 20 { r.append("words") }
        if level >= 5 { r.append("l5") }; if level >= 10 { r.append("l10") }
        return r
    }

    // MARK: flashcards (Leitner boxes: 1,2,4,8,16 days)
    func queue() -> [Int] {
        let today = Cal.dayKey()
        var due: [Int] = [], new: [Int] = []
        for i in Content.vocab.indices {
            if let c = s.cards[String(i)] { if c.due <= today { due.append(i) } } else { new.append(i) }
        }
        return due + Array(new.prefix(5))
    }
    func answer(_ i: Int, known: Bool) {
        var c = s.cards[String(i)] ?? Card()
        let gaps = [0, 1, 2, 4, 8, 16]
        c.box = known ? min(c.box + 1, 5) : 1
        let gap = known ? gaps[c.box] : 0
        c.due = Cal.dayKey(Cal.cal.date(byAdding: .day, value: gap, to: Date())!)
        s.cards[String(i)] = c
        if known { s.extraXP += 2 }
    }

    // MARK: recording folders: ~/workspace/DeenDay/Recordings/yyyy-mm-dd/<platform>
    @discardableResult func makeFolders(_ day: String) -> URL {
        let base = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("workspace/DeenDay/Recordings/\(day)")
        for p in Content.platforms { try? FileManager.default.createDirectory(at: base.appendingPathComponent(p.id), withIntermediateDirectories: true) }
        return base
    }
}
