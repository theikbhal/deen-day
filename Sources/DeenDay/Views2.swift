import SwiftUI
import AppKit

struct PlanView: View {
    let title: String; let icon: String
    let today: (String, String); let rows: [(String, String)]; let extra: String
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(title).font(.largeTitle.bold())
                VStack(alignment: .leading, spacing: 6) {
                    Label("Today · \(Cal.dayName(Date()))", systemImage: icon).foregroundStyle(.secondary)
                    Text(today.0).font(.title.bold()); Text(today.1)
                }.card()
                VStack(alignment: .leading, spacing: 8) {
                    Text("This week's plan (Mon → Sun)").font(.headline)
                    ForEach(0..<7, id: \.self) { i in
                        HStack(alignment: .top) {
                            Text(Cal.dayNames[i]).frame(width: 100, alignment: .leading).fontWeight(i == Cal.dayIndex(Date()) ? .bold : .regular)
                            VStack(alignment: .leading) { Text(rows[i].0).fontWeight(.semibold); Text(rows[i].1).font(.caption).foregroundStyle(.secondary) }
                            Spacer()
                        }.padding(6).background(i == Cal.dayIndex(Date()) ? Theme.blue.opacity(0.15) : Color.clear).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }.card()
                if !extra.isEmpty { Text(extra).font(.callout).foregroundStyle(.secondary) }
            }.padding(24)
        }
    }
}

struct QuranView: View {
    var body: some View {
        PlanView(title: "Quran Days", icon: "book.fill", today: Content.quranPlan(Date()), rows: (0..<7).map { i in
            let d = Cal.cal.date(byAdding: .day, value: i - Cal.dayIndex(Date()), to: Date())!; return Content.quranPlan(d) },
                 extra: "Last 20 surahs (95–114): " + Content.smallSurahs.joined(separator: ", "))
    }
}

struct ZikirView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        let z = Content.zikir[Cal.dayIndex(Date())]
        let c = store.s.count[Cal.dayKey()] ?? 0
        ScrollView {
            VStack(spacing: 16) {
                Text("Zikir of \(z.name)").font(.largeTitle.bold())
                VStack(spacing: 10) {
                    Text(z.ar).font(.system(size: 56)); Text(z.tr).font(.title2)
                    Text("\(c) / 100").font(.system(size: 44, weight: .bold))
                    ProgressView(value: min(Double(c) / 100.0, 1)).frame(width: 300)
                    HStack {
                        Button("+1") { store.tapZikir() }.keyboardShortcut(.space, modifiers: []).buttonStyle(.borderedProminent).controlSize(.large)
                        Button("+10") { store.tapZikir(10) }
                        Button("Reset") { store.s.count[Cal.dayKey()] = 0 }
                    }
                    Text("Press Space to count. Reaching 100 completes today's zikir habit.").font(.caption).foregroundStyle(.secondary)
                }.card()
                PlanView(title: "Weekly zikir", icon: "circle.dashed", today: (z.tr, z.ar), rows: Content.zikir.map { ($0.tr, $0.ar) }, extra: "").frame(height: 520)
            }.padding(24)
        }
    }
}

struct DuaView: View {
    var body: some View {
        let i = Cal.dayIndex(Date()); let d = Content.duas[i]
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Dua of the Day").font(.largeTitle.bold())
                VStack(spacing: 10) {
                    Text(d.ar).font(.system(size: 34)).multilineTextAlignment(.center); Text(d.tr).italic(); Text(d.en)
                }.frame(maxWidth: .infinity).card()
                ForEach(0..<7, id: \.self) { n in
                    HStack(alignment: .top) { Text(Cal.dayNames[n]).frame(width: 100, alignment: .leading).fontWeight(n == i ? .bold : .regular); Text(Content.duas[n].en).font(.callout) }
                        .padding(6).background(n == i ? Theme.blue.opacity(0.15) : Color.clear).clipShape(RoundedRectangle(cornerRadius: 8))
                }
                Text("Add your own personal duas in Notes. Priorities: ikhlas, istiqamah, aafiyat, success in akhirah & dunya.").font(.callout).foregroundStyle(.secondary)
            }.padding(24)
        }
    }
}

struct FlashcardView: View {
    @EnvironmentObject var store: Store
    @State var q: [Int] = []
    @State var flipped = false
    @State var started = false
    @State var reviewed = 0
    var body: some View {
        VStack(spacing: 18) {
            Text("Arabic Words").font(.largeTitle.bold())
            Text("\(Content.vocab.count) words loaded · spaced repetition (1, 2, 4, 8, 16 days)").foregroundStyle(.secondary)
            if let i = q.first {
                let w = Content.vocab[i]
                VStack(spacing: 10) {
                    Text(w.ar).font(.system(size: 72))
                    if flipped { Text(w.tr).font(.title2); Text(w.en).font(.title.bold()) } else { Text("Tap to reveal").foregroundStyle(.secondary) }
                }.frame(maxWidth: 520, minHeight: 240).card().onTapGesture { flipped.toggle() }
                HStack {
                    Button("Again") { next(i, false) }
                    Button("Know it") { next(i, true) }.buttonStyle(.borderedProminent)
                }.disabled(!flipped)
                Text("\(q.count) left in this session").font(.caption).foregroundStyle(.secondary)
            } else {
                Text(started ? "Session complete — barakAllahu feek! 🎉" : "Nothing due today. Come back tomorrow.").font(.title2)
                Button("Study 5 more new words") { q = Array((0..<Content.vocab.count).filter { store.s.cards[String($0)] == nil }.prefix(5)); started = true }
            }
            Text("Add more words (up to 1000) in ~/workspace/DeenDay/vocab.txt — one per line: arabic|transliteration|meaning").font(.caption).foregroundStyle(.secondary)
            Spacer()
        }.padding(24).frame(maxWidth: .infinity).onAppear { if !started { q = store.queue(); started = !q.isEmpty } }
    }
    func next(_ i: Int, _ known: Bool) {
        store.answer(i, known: known); reviewed += 1
        q.removeFirst(); if !known { q.append(i) }
        flipped = false
        if q.isEmpty && !store.isDone("arabic", Cal.dayKey()) { store.toggle("arabic", Cal.dayKey()) }
    }
}

struct TodoView: View {
    @EnvironmentObject var store: Store
    @State var newTitle = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("To-do").font(.largeTitle.bold())
            Text("Drag rows to reorder · swipe or press Delete to remove · +5 XP per completed task").font(.caption).foregroundStyle(.secondary)
            HStack {
                TextField("New task…", text: $newTitle).textFieldStyle(.roundedBorder).onSubmit(add)
                Button("Add", action: add).keyboardShortcut(.return, modifiers: [])
            }
            List {
                ForEach($store.s.todos) { $t in
                    HStack {
                        Image(systemName: "line.3.horizontal").foregroundStyle(.secondary)
                        Toggle("", isOn: Binding(get: { t.done }, set: { v in if v && !t.done { store.s.extraXP += 5 }; t.done = v })).toggleStyle(.checkbox).labelsHidden()
                        TextField("Task", text: $t.title).textFieldStyle(.plain).strikethrough(t.done)
                    }
                }
                .onMove { store.s.todos.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { store.s.todos.remove(atOffsets: $0) }
            }
        }.padding(24)
    }
    func add() { let t = newTitle.trimmingCharacters(in: .whitespaces); if !t.isEmpty { store.s.todos.append(Todo(title: t)); newTitle = "" } }
}

struct NotesView: View {
    @EnvironmentObject var store: Store
    @State var sel: UUID?
    var body: some View {
        HSplitView {
            VStack {
                List(selection: $sel) { ForEach(store.s.notes) { n in Text(n.title.isEmpty ? "Untitled" : n.title).tag(n.id) }.onDelete { store.s.notes.remove(atOffsets: $0) } }
                Button("New note") { let n = Note(); store.s.notes.insert(n, at: 0); sel = n.id }.padding(8)
            }.frame(minWidth: 200, maxWidth: 280)
            if let i = store.s.notes.firstIndex(where: { $0.id == sel }) {
                VStack(alignment: .leading) {
                    TextField("Title", text: $store.s.notes[i].title).font(.title2).textFieldStyle(.plain)
                    Text(store.s.notes[i].date).font(.caption).foregroundStyle(.secondary)
                    TextEditor(text: $store.s.notes[i].body).font(.body)
                    Button("Delete note", role: .destructive) { store.s.notes.remove(at: i); sel = nil }
                }.padding()
            } else { Text("Select or create a note").foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity) }
        }
    }
}

struct ReflectView: View {
    @EnvironmentObject var store: Store
    @State var date = Date()
    var body: some View {
        let k = "reflect-" + Cal.dayKey(date)
        VStack(alignment: .leading, spacing: 10) {
            HStack { Text("Reflect").font(.largeTitle.bold()); Spacer(); DatePicker("", selection: $date, displayedComponents: .date).labelsHidden() }
            Text("What did I do for Allah today? What went well? Where did I slip? What will I do tomorrow (istiqamah)? Who can I make dua for?").foregroundStyle(.secondary)
            TextEditor(text: store.textBinding(k)).font(.body).overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.blue.opacity(0.3)))
            Text("\(store.s.text.keys.filter { $0.hasPrefix("reflect-") && !(store.s.text[$0] ?? "").isEmpty }.count) reflections written so far").font(.caption).foregroundStyle(.secondary)
        }.padding(24)
    }
}

struct RecordView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        let day = Cal.dayKey()
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Record & Share").font(.largeTitle.bold())
                Text("Folders are named by date: ~/workspace/DeenDay/Recordings/\(day)/<platform>").foregroundStyle(.secondary)
                Button("Create today's folders & open in Finder") { NSWorkspace.shared.open(store.makeFolders(day)) }.buttonStyle(.borderedProminent)
                ForEach(Content.platforms) { p in
                    HStack {
                        VStack(alignment: .leading) { Text(p.name).font(.headline); Text(p.spec).font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        Toggle("Posted today", isOn: Binding(get: { store.s.posted[day]?.contains(p.id) ?? false }, set: { v in
                            var a = store.s.posted[day] ?? []; a.removeAll { $0 == p.id }; if v { a.append(p.id) }; store.s.posted[day] = a })).toggleStyle(.checkbox)
                    }.card()
                }
                Text("Platform specs change — double-check current limits before exporting.").font(.caption).foregroundStyle(.secondary)
            }.padding(24)
        }
    }
}

struct ResourcesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Resources").font(.largeTitle.bold())
                ForEach(Content.resources, id: \.0) { r in
                    VStack(alignment: .leading) { Link(r.0, destination: URL(string: r.1)!).font(.headline); Text(r.2).foregroundStyle(.secondary) }.card()
                }
                Text("Always verify rulings with a trusted scholar.").font(.caption).foregroundStyle(.secondary)
            }.padding(24)
        }
    }
}

struct RoadmapView: View {
    let done = ["Mac app, blue + dark/light theme", "Onboarding & intentions (niyyah)", "Daily checklist with XP, coins, energy, levels, badges", "Daily / weekly / monthly / yearly streaks", "ISO naming: 2026-12-12, 2026-W50 (Mon–Sun), 2026-12",
                "Zikir by weekday with counter", "Namaz modes by weekday + 20 rakat nafil", "Quran days (Yaseen, Mulk, Sajdah, Kahf, last 20 surahs)", "Arabic flashcards with spaced repetition (~70 words, expandable)",
                "Dua of the day", "Weekly themes: Zikir, Quran, Namaz, Dua, Masjid, Madrasa", "Month view", "Drag-to-reorder to-do", "Notes & Reflect", "Record folders + platform specs", "Resources, Help, AI prompts, GitHub build"]
    let todo = ["Prayer times & notifications (adhan reminders)", "Hijri date & Ramadan / white-day detection", "300–1000 built-in Quran words", "Full Quran reader + audio", "Coin shop / rewards", "iCloud sync & export backup",
                "Menu-bar widget", "Weekly review report", "Per-habit custom schedules", "Quran memorisation tracker per surah", "Share cards for IG/X"]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Roadmap").font(.largeTitle.bold())
                VStack(alignment: .leading, spacing: 6) { Text("✅ Implemented").font(.headline); ForEach(done, id: \.self) { Text("✅ " + $0) } }.card()
                VStack(alignment: .leading, spacing: 6) { Text("⬜ Not yet").font(.headline); ForEach(todo, id: \.self) { Text("⬜ " + $0) } }.card()
            }.padding(24)
        }
    }
}

struct HelpView: View {
    @AppStorage("repoURL") var repoURL = "https://github.com/<your-username>/deen-day"
    let buildPrompt = "Build a native macOS SwiftUI app 'Deen Day' for a daily/weekly/monthly Islamic habit rhythm: weekday zikir, namaz modes, Quran days, Arabic flashcards with spaced repetition, dua of the day, weekly themes, streaks, XP/coins/levels/badges, notes, reflection, draggable to-do, blue + dark theme, ISO date naming (yyyy-mm-dd, yyyy-Www Mon-Sun). Prioritise ikhlas, istiqamah, aafiyat and success in akhirah and dunya."
    let coachPrompt = "You are my deen coach. Today is <DATE>, week theme <THEME>. Priorities: ikhlas, istiqamah, aafiyat, success in akhirah & dunya. Give a realistic plan (max 5 items), one reflection question and one dua. Cite Quran/authentic hadith and remind me to verify with a scholar."
    func copy(_ s: String) { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(s, forType: .string) }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Help").font(.largeTitle.bold())
                DisclosureGroup("How to use") { Text("1. Open Today, tick habits.\n2. Use Zikir (Space to count), Namaz, Quran, Dua pages for today's portion.\n3. Pick a weekly theme in Week.\n4. Review Arabic cards daily.\n5. Reflect at night; write Notes any time.\n6. A day is active with 4+ habits; streaks grow from active days.\n7. Data: ~/Library/Application Support/DeenDay/state.json (back it up).").padding(.top, 6) }.card()
                DisclosureGroup("Date naming standard") { Text("Day 2026-12-12 · Week 2026-W50 (Monday start, Sunday end, ISO 8601) · Month 2026-12 · Year 2026.").padding(.top, 6) }.card()
                DisclosureGroup("AI prompts") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Prompt used to build this app").font(.headline); Text(buildPrompt).textSelection(.enabled); Button("Copy") { copy(buildPrompt) }
                        Text("Daily coach prompt").font(.headline); Text(coachPrompt).textSelection(.enabled); Button("Copy") { copy(coachPrompt) }
                    }.padding(.top, 6)
                }.card()
                DisclosureGroup("GitHub & build") {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Repo URL", text: $repoURL).textFieldStyle(.roundedBorder)
                        Button("Open repo") { if let u = URL(string: repoURL) { NSWorkspace.shared.open(u) } }
                        Text("Publish: bash scripts/publish.sh\nInstall: bash scripts/install.sh\nCI: .github/workflows/build.yml builds on every push (Actions tab).").textSelection(.enabled)
                    }.padding(.top, 6)
                }.card()
            }.padding(24)
        }
    }
}
