import SwiftUI
import AppKit

@main
struct DeenDayApp: App {
    @StateObject var store = Store()
    @AppStorage("appearance") var appearance = "system"
    var scheme: ColorScheme? { appearance == "dark" ? .dark : (appearance == "light" ? .light : nil) }
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).preferredColorScheme(scheme).tint(Theme.blue)
                .frame(minWidth: 1000, minHeight: 660)
        }
    }
}

extension View {
    func card() -> some View {
        self.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.blue.opacity(0.18)))
    }
}

enum AppSection: String, CaseIterable, Identifiable {
    case today, week, month, streaks, zikir, namaz, quran, arabic, dua, todo, notes, reflect, record, resources, roadmap, help
    var id: String { rawValue }
    var title: String { self == .todo ? "To-do" : (self == .arabic ? "Arabic Words" : rawValue.capitalized) }
    var icon: String {
        ["today": "sun.max.fill", "week": "calendar.day.timeline.left", "month": "calendar", "streaks": "flame.fill", "zikir": "circle.dashed",
         "namaz": "moon.stars.fill", "quran": "book.fill", "arabic": "textformat.abc", "dua": "sparkles", "todo": "checklist", "notes": "note.text",
         "reflect": "pencil", "record": "film", "resources": "link", "roadmap": "map", "help": "questionmark.circle"][rawValue] ?? "star"
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @State var sel: AppSection? = .today
    var body: some View {
        if !store.s.onboarded { OnboardingView() } else {
            NavigationSplitView {
                VStack(spacing: 0) {
                    List(selection: $sel) { ForEach(AppSection.allCases) { sec in Label(sec.title, systemImage: sec.icon).tag(sec) } }
                    Divider()
                    SidebarFooter()
                }.navigationSplitViewColumnWidth(min: 210, ideal: 240)
            } detail: { detail(sel ?? .today) }
        }
    }
    @ViewBuilder func detail(_ s: AppSection) -> some View {
        switch s {
        case .today: TodayView()
        case .week: WeekView()
        case .month: MonthView()
        case .streaks: StreaksView()
        case .zikir: ZikirView()
        case .namaz: PlanView(title: "Namaz Modes", icon: "moon.stars.fill", today: Content.namaz[Cal.dayIndex(Date())], rows: Content.namaz,
                              extra: "Sunnah: 12 rakat Muakkadah. Hajat/Shukr/Tawbah: 2 rakat each. Tahajjud: 2–8 rakat. Nafil 20 rakat: once a week (or at least monthly).")
        case .quran: QuranView()
        case .arabic: FlashcardView()
        case .dua: DuaView()
        case .todo: TodoView()
        case .notes: NotesView()
        case .reflect: ReflectView()
        case .record: RecordView()
        case .resources: ResourcesView()
        case .roadmap: RoadmapView()
        case .help: HelpView()
        }
    }
}

struct SidebarFooter: View {
    @EnvironmentObject var store: Store
    @AppStorage("appearance") var appearance = "system"
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Level \(store.level) · \(store.levelName)").font(.headline)
            ProgressView(value: min(max(store.levelProgress, 0), 1))
            Text("⚡ \(store.totalXP) XP   🪙 \(store.coins) coins   🔥 \(store.dayStreak)").font(.caption).foregroundStyle(.secondary)
            Picker("Theme", selection: $appearance) { Text("System").tag("system"); Text("Light").tag("light"); Text("Dark").tag("dark") }.pickerStyle(.segmented).labelsHidden()
        }.padding(12)
    }
}

// MARK: Onboarding
struct OnboardingView: View {
    @EnvironmentObject var store: Store
    @State var page = 0
    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "moon.stars.fill").font(.system(size: 64)).foregroundStyle(Theme.blue)
            switch page {
            case 0:
                Text("Bismillah — Deen Day").font(.largeTitle.bold())
                Text("A daily, weekly and monthly rhythm for zikir, namaz, Quran, dua and learning.").multilineTextAlignment(.center)
                TextField("Your name", text: $store.s.name).textFieldStyle(.roundedBorder).frame(width: 280)
            case 1:
                Text("Your intentions (niyyah)").font(.title.bold())
                Text("Pick what matters most. These stay at the top of your day.").foregroundStyle(.secondary)
                VStack(alignment: .leading) {
                    ForEach(Content.pillars, id: \.self) { p in
                        Toggle(p, isOn: Binding(get: { store.s.focus.contains(p) }, set: { on in
                            if on { store.s.focus.append(p) } else { store.s.focus.removeAll { $0 == p } } })).toggleStyle(.checkbox)
                    }
                }
            case 2:
                Text("How it works").font(.title.bold())
                VStack(alignment: .leading, spacing: 8) {
                    Text("• Each weekday has its own zikir, namaz mode, Quran portion and dua.")
                    Text("• Tick habits to earn XP, coins, levels and badges.")
                    Text("• A day is 'active' with 4+ habits. Streaks: day, week (4+ days), month (15+), year (200+).")
                    Text("• Weeks run Monday → Sunday (ISO 8601): 2026-W50.")
                    Text("• Pick a theme for each week: Zikir, Quran, Namaz, Dua, Masjid or Madrasa.")
                }
            default:
                Text("Ready, \(store.s.name.isEmpty ? "friend" : store.s.name)!").font(.largeTitle.bold())
                Text("Istiqamah over perfection. A little, consistently.").foregroundStyle(.secondary)
            }
            HStack {
                if page > 0 { Button("Back") { page -= 1 } }
                Button(page < 3 ? "Next" : "Start") { if page < 3 { page += 1 } else { store.s.onboarded = true } }.buttonStyle(.borderedProminent)
            }
            Spacer()
        }.padding(40).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: Today
struct EnergyRing: View {
    let value: Double
    var body: some View {
        ZStack {
            Circle().stroke(Theme.blue.opacity(0.15), lineWidth: 12)
            Circle().trim(from: 0, to: value).stroke(Theme.blue, style: StrokeStyle(lineWidth: 12, lineCap: .round)).rotationEffect(.degrees(-90))
            VStack { Text("\(Int(value * 100))%").font(.title.bold()); Text("energy").font(.caption).foregroundStyle(.secondary) }
        }.frame(width: 110, height: 110)
    }
}

struct TodayView: View {
    @EnvironmentObject var store: Store
    @State var date = Date()
    var key: String { Cal.dayKey(date) }
    var body: some View {
        let i = Cal.dayIndex(date)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(key).font(.largeTitle.bold())
                        Text("\(Cal.dayName(date)) · \(Cal.weekLabel(date)) · \(store.theme(for: date).title)").foregroundStyle(.secondary)
                    }
                    Spacer()
                    DatePicker("", selection: $date, displayedComponents: .date).labelsHidden()
                }
                HStack(spacing: 16) {
                    EnergyRing(value: store.energy(date))
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Niyyah for today").font(.headline)
                        TextField("Bismillah — my intention today…", text: store.textBinding("niyyah-" + key)).textFieldStyle(.roundedBorder)
                        if !store.s.focus.isEmpty { Text(store.s.focus.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary) }
                    }
                }.card()
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 12)], spacing: 12) {
                    mini("Zikir", Content.zikir[i].tr, "circle.dashed")
                    mini("Namaz", Content.namaz[i].0, "moon.stars.fill")
                    mini("Quran", Content.quranPlan(date).0, "book.fill")
                    mini("Dua", Content.duas[i].tr.components(separatedBy: " (").first ?? "", "sparkles")
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Daily checklist").font(.headline)
                    ForEach(Content.daily) { h in
                        Toggle(isOn: store.binding(h.id, key)) { Label("\(h.title)   +\(h.xp) XP", systemImage: h.icon) }.toggleStyle(.checkbox)
                    }
                }.card()
            }.padding(24)
        }
    }
    func mini(_ t: String, _ v: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) { Label(t, systemImage: icon).font(.caption).foregroundStyle(.secondary); Text(v).font(.headline).lineLimit(2) }.card()
    }
}

// MARK: Week
struct WeekView: View {
    @EnvironmentObject var store: Store
    @State var date = Date()
    var body: some View {
        let wk = Cal.weekKey(date)
        let theme = store.theme(for: date)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(Cal.weekLabel(date)).font(.title.bold())
                    Spacer()
                    Button { date = Cal.cal.date(byAdding: .day, value: -7, to: date)! } label: { Image(systemName: "chevron.left") }
                    Button("This week") { date = Date() }
                    Button { date = Cal.cal.date(byAdding: .day, value: 7, to: date)! } label: { Image(systemName: "chevron.right") }
                }
                Text("Weeks run Monday → Sunday (ISO 8601).").font(.caption).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 8) {
                    Picker("Weekly theme", selection: Binding(get: { theme }, set: { store.s.weekTheme[wk] = $0.rawValue })) {
                        ForEach(WeekTheme.allCases) { t in Label(t.title, systemImage: t.icon).tag(t) }
                    }
                    Text(theme.blurb).foregroundStyle(.secondary)
                    ForEach(Array(theme.goals.enumerated()), id: \.offset) { n, g in
                        Toggle("\(g)  +20 XP", isOn: store.binding("goal-\(theme.rawValue)-\(n)", wk)).toggleStyle(.checkbox)
                    }
                }.card()
                VStack(alignment: .leading, spacing: 8) {
                    Text("Weekly habits").font(.headline)
                    ForEach(Content.weekly) { h in Toggle("\(h.title)  +\(h.xp) XP", isOn: store.binding(h.id, wk)).toggleStyle(.checkbox) }
                }.card()
                VStack(alignment: .leading, spacing: 6) {
                    Text("The week at a glance").font(.headline)
                    ForEach(0..<7, id: \.self) { i in
                        let d = Cal.cal.date(byAdding: .day, value: i, to: Cal.weekStart(date))!
                        HStack {
                            Circle().fill(store.activeDays.contains(Cal.dayKey(d)) ? Theme.blue : Color.gray.opacity(0.3)).frame(width: 10, height: 10)
                            Text("\(Cal.dayNames[i]) \(Cal.fmt("MM-dd", d))").frame(width: 130, alignment: .leading)
                            Text("\(Content.zikir[i].tr) · \(Content.namaz[i].0) · \(Content.quranPlan(d).0)").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }.card()
            }.padding(24)
        }
    }
}

// MARK: Month
struct MonthView: View {
    @EnvironmentObject var store: Store
    @State var date = Date()
    var body: some View {
        let mk = Cal.monthKey(date)
        let first = Cal.cal.date(from: Cal.cal.dateComponents([.year, .month], from: date))!
        let n = Cal.cal.range(of: .day, in: .month, for: date)!.count
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(mk + " · " + Cal.fmt("MMMM", date)).font(.title.bold())
                    Spacer()
                    Button { date = Cal.cal.date(byAdding: .month, value: -1, to: date)! } label: { Image(systemName: "chevron.left") }
                    Button("This month") { date = Date() }
                    Button { date = Cal.cal.date(byAdding: .month, value: 1, to: date)! } label: { Image(systemName: "chevron.right") }
                }
                VStack(alignment: .leading) {
                    HStack { ForEach(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], id: \.self) { Text($0).font(.caption).frame(maxWidth: .infinity) } }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                        ForEach(0..<Cal.dayIndex(first), id: \.self) { _ in Color.clear.frame(height: 34) }
                        ForEach(1...n, id: \.self) { day in
                            let d = Cal.cal.date(byAdding: .day, value: day - 1, to: first)!
                            let e = store.energy(d)
                            Text("\(day)").frame(maxWidth: .infinity, minHeight: 34)
                                .background(Theme.blue.opacity(0.08 + 0.8 * e)).foregroundColor(e > 0.5 ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    Text("\(store.activeDays.filter { $0.hasPrefix(mk) }.count) active days this month").font(.caption).foregroundStyle(.secondary)
                }.card()
                VStack(alignment: .leading, spacing: 8) {
                    Text("Monthly habits").font(.headline)
                    ForEach(Content.monthly) { h in Toggle("\(h.title)  +\(h.xp) XP", isOn: store.binding(h.id, mk)).toggleStyle(.checkbox) }
                }.card()
            }.padding(24)
        }
    }
}

// MARK: Streaks
struct StreaksView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Streaks & Rewards").font(.largeTitle.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 12)], spacing: 12) {
                    stat("Daily", store.dayStreak, "days · 4+ habits")
                    stat("Weekly", store.weekStreak, "weeks · 4+ active days")
                    stat("Monthly", store.monthStreak, "months · 15+ active days")
                    stat("Yearly", store.yearStreak, "years · 200+ active days")
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Level \(store.level) · \(store.levelName)").font(.title2.bold())
                    ProgressView(value: min(max(store.levelProgress, 0), 1))
                    Text("⚡ Energy today \(Int(store.energy(Date()) * 100))%   XP \(store.totalXP) (next level at \(store.levelStart(store.level + 1)))   🪙 \(store.coins) coins").font(.callout)
                }.card()
                Text("Badges").font(.title2.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 12)], spacing: 12) {
                    ForEach(Store.badges) { b in
                        let on = store.earnedBadges.contains(b.id)
                        VStack(spacing: 6) {
                            Image(systemName: b.icon).font(.largeTitle).foregroundStyle(on ? Theme.blue : .gray)
                            Text(b.title).font(.headline); Text(b.hint).font(.caption).foregroundStyle(.secondary)
                        }.card().opacity(on ? 1 : 0.45)
                    }
                }
            }.padding(24)
        }
    }
    func stat(_ t: String, _ n: Int, _ s: String) -> some View {
        VStack(alignment: .leading) { Text(t).foregroundStyle(.secondary); Text("🔥 \(n)").font(.system(size: 40, weight: .bold)); Text(s).font(.caption).foregroundStyle(.secondary) }.card()
    }
}
