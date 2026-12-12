import Foundation
import SwiftUI

enum Theme { static let blue = Color(red: 0.12, green: 0.40, blue: 0.88); static let deep = Color(red: 0.04, green: 0.16, blue: 0.45) }

// Calendar standard: ISO-8601. Week = Monday (start) to Sunday (end). Keys: 2026-12-12, 2026-W50, 2026-12, 2026
enum Cal {
    static let cal: Calendar = { var c = Calendar(identifier: .iso8601); c.firstWeekday = 2; c.minimumDaysInFirstWeek = 4; return c }()
    static func fmt(_ f: String, _ d: Date) -> String {
        let df = DateFormatter(); df.calendar = cal; df.locale = Locale(identifier: "en_US_POSIX"); df.dateFormat = f; return df.string(from: d)
    }
    static func dayKey(_ d: Date = Date()) -> String { fmt("yyyy-MM-dd", d) }
    static func monthKey(_ d: Date = Date()) -> String { fmt("yyyy-MM", d) }
    static func yearKey(_ d: Date = Date()) -> String { fmt("yyyy", d) }
    static func weekNumber(_ d: Date) -> Int { cal.component(.weekOfYear, from: d) }
    static func weekKey(_ d: Date = Date()) -> String { String(format: "%04d-W%02d", cal.component(.yearForWeekOfYear, from: d), weekNumber(d)) }
    static func weekStart(_ d: Date) -> Date { cal.dateInterval(of: .weekOfYear, for: d)!.start }
    static func weekEnd(_ d: Date) -> Date { cal.date(byAdding: .day, value: 6, to: weekStart(d))! }
    static func weekLabel(_ d: Date) -> String { "\(weekKey(d)) · \(fmt("MMM d", weekStart(d))) – \(fmt("MMM d", weekEnd(d)))" }
    static func dayName(_ d: Date) -> String { fmt("EEEE", d) }
    static func dayIndex(_ d: Date) -> Int { (cal.component(.weekday, from: d) + 5) % 7 } // Mon = 0 ... Sun = 6
    static func date(_ key: String) -> Date? { let df = DateFormatter(); df.calendar = cal; df.locale = Locale(identifier: "en_US_POSIX"); df.dateFormat = "yyyy-MM-dd"; return df.date(from: key) }
    static let dayNames = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
}

struct Habit: Identifiable, Hashable { let id: String; let title: String; let icon: String; let xp: Int }
struct Platform: Identifiable { let id: String; let name: String; let spec: String }

enum WeekTheme: String, CaseIterable, Identifiable, Codable {
    case zikir, quran, namaz, dua, masjid, madrasa
    var id: String { rawValue }
    var title: String { rawValue.capitalized + " Week" }
    var icon: String { ["zikir": "circle.dashed", "quran": "book.fill", "namaz": "moon.stars.fill", "dua": "sparkles", "masjid": "building.columns.fill", "madrasa": "graduationcap.fill"][rawValue] ?? "star.fill" }
    var blurb: String {
        switch self {
        case .zikir: return "Make remembrance of Allah constant: morning/evening adhkar and your daily zikir."
        case .quran: return "Stay with the Quran: daily recitation, memorise a little, understand a little."
        case .namaz: return "Perfect the five prayers, then add nafil, Duha and Tahajjud."
        case .dua: return "Ask Allah for everything: dunya and akhirah, for yourself, parents and ummah."
        case .masjid: return "Attach your heart to the masjid: congregation, Jumuah, service."
        case .madrasa: return "Seek knowledge: attend a class, revise Arabic, teach one thing."
        }
    }
    var goals: [String] {
        switch self {
        case .zikir: return ["Complete daily zikir 5+ days", "Morning & evening adhkar 5 days", "Learn one new adhkar after salah"]
        case .quran: return ["Recite Quran 6+ days", "Memorise one new ayah or short surah", "Listen to a tafsir session"]
        case .namaz: return ["All 5 fard on time, 5+ days", "Pray Duha on 3 days", "Pray Tahajjud at least once"]
        case .dua: return ["Write your personal dua list", "Make dua for parents & family", "Dua in the last hour of Friday"]
        case .masjid: return ["Pray Fajr or Isha in the masjid", "Go early to Jumuah", "Serve the masjid (clean/volunteer)"]
        case .madrasa: return ["Attend or study one class", "Revise Arabic words 5 days", "Teach someone one thing"]
        }
    }
}

enum Content {
    static let daily: [Habit] = [
        Habit(id: "fajr", title: "Fajr", icon: "sunrise.fill", xp: 10), Habit(id: "dhuhr", title: "Dhuhr", icon: "sun.max.fill", xp: 10),
        Habit(id: "asr", title: "Asr", icon: "sun.min.fill", xp: 10), Habit(id: "maghrib", title: "Maghrib", icon: "sunset.fill", xp: 10),
        Habit(id: "isha", title: "Isha", icon: "moon.fill", xp: 10),
        Habit(id: "zikir", title: "Zikir of the day (100×)", icon: "circle.dashed", xp: 15),
        Habit(id: "quran", title: "Quran of the day", icon: "book.fill", xp: 15),
        Habit(id: "namaz", title: "Namaz mode of the day", icon: "moon.stars.fill", xp: 15),
        Habit(id: "dua", title: "Dua of the day", icon: "sparkles", xp: 10),
        Habit(id: "arabic", title: "Arabic words review", icon: "textformat.abc", xp: 10),
        Habit(id: "sadaqah", title: "Sadaqah / a good deed", icon: "heart.fill", xp: 10),
        Habit(id: "reflect", title: "Reflect & write notes", icon: "pencil", xp: 10)]
    static let weekly: [Habit] = [
        Habit(id: "nafil20", title: "20 rakat nafil (weekly)", icon: "moon.stars.fill", xp: 40),
        Habit(id: "masjid", title: "Visit the masjid for a prayer", icon: "building.columns.fill", xp: 30),
        Habit(id: "madrasa", title: "Attend a class / madrasa", icon: "graduationcap.fill", xp: 30),
        Habit(id: "fast", title: "Fast Monday or Thursday", icon: "leaf.fill", xp: 30),
        Habit(id: "family", title: "Call or visit family", icon: "heart.fill", xp: 20)]
    static let monthly: [Habit] = [
        Habit(id: "nafil20m", title: "20 rakat nafil (monthly)", icon: "moon.stars.fill", xp: 50),
        Habit(id: "white", title: "Fast the white days (13–15 Hijri)", icon: "leaf.fill", xp: 50),
        Habit(id: "sadaqahm", title: "Support a masjid or madrasa", icon: "heart.fill", xp: 30),
        Habit(id: "review", title: "Monthly review of goals", icon: "checkmark.circle", xp: 30)]
    static var xpTable: [String: Int] { Dictionary(uniqueKeysWithValues: (daily + weekly + monthly).map { ($0.id, $0.xp) }) }
    static let dailyIDs = Set(daily.map { $0.id })
    static let levels = ["Seeker", "Student", "Steadfast", "Devoted", "Mindful", "Mukhlis (Sincere)", "Guardian", "Illuminated", "Muhsin", "Lover of Allah"]
    static let pillars = ["Ikhlas (sincerity)", "Istiqamah (consistency)", "Aafiyat (well-being)", "Success in Akhirah & Dunya"]

    // Mon ... Sun
    static let zikir: [(name: String, ar: String, tr: String)] = [
        ("Monday", "سُبْحَانَ اللّٰه", "SubhanAllah"), ("Tuesday", "الْحَمْدُ لِلّٰه", "Alhamdulillah"),
        ("Wednesday", "لَا إِلٰهَ إِلَّا اللّٰه", "La ilaha illallah"), ("Thursday", "اللّٰهُ أَكْبَر", "Allahu Akbar"),
        ("Friday", "اللّٰهُمَّ صَلِّ عَلَى مُحَمَّد", "Darood (Allahumma salli ala Muhammad)"),
        ("Saturday", "أَسْتَغْفِرُ اللّٰه", "Astaghfirullah"), ("Sunday", "اللّٰه", "Allah")]
    static let namaz: [(String, String)] = [
        ("Sunnah", "Sunnah Muakkadah with the fard: 12 rakat (2 Fajr, 4+2 Dhuhr, 2 Maghrib, 2 Isha)."),
        ("Nafil – Duha", "2–8 rakat after sunrise has risen well."),
        ("Salatul Hajat", "2 rakat, then make dua for your need."),
        ("Salatush Shukr", "2 rakat of gratitude for Allah's blessings."),
        ("Salatut Tawbah", "2 rakat, then sincere istighfar."),
        ("Tahajjud", "2–8 rakat in the last third of the night."),
        ("Nafil 20 rakat", "Weekly 20 rakat of nafil, split across the day in pairs.")]
    static let quran: [(String, String)] = [
        ("Surah Yaseen (36)", "Recite or listen, reflect on the meaning."),
        ("Surah Al-Mulk (67)", "Recite before sleeping (reported in Tirmidhi)."),
        ("Surah As-Sajdah (32)", "The Prophet ﷺ recited it with Al-Mulk before sleep (Tirmidhi)."),
        ("Small surah (rotating)", "Memorise/revise one of the last 20 surahs."),
        ("Surah Al-Kahf (18)", "Sunnah of Friday."),
        ("Small surah (rotating)", "Memorise/revise one of the last 20 surahs."),
        ("Murajaah (revision)", "Revise all small surahs you know.")]
    static let smallSurahs = ["At-Tin (95)", "Al-Alaq (96)", "Al-Qadr (97)", "Al-Bayyina (98)", "Az-Zalzalah (99)", "Al-Adiyat (100)", "Al-Qaria (101)", "At-Takathur (102)", "Al-Asr (103)", "Al-Humaza (104)", "Al-Fil (105)", "Quraysh (106)", "Al-Maun (107)", "Al-Kawthar (108)", "Al-Kafirun (109)", "An-Nasr (110)", "Al-Masad (111)", "Al-Ikhlas (112)", "Al-Falaq (113)", "An-Nas (114)"]
    static func quranPlan(_ d: Date) -> (String, String) {
        let i = Cal.dayIndex(d)
        if i == 3 || i == 5 { let n = Calendar.current.ordinality(of: .day, in: .year, for: d) ?? 0; return ("Small surah: " + smallSurahs[n % 20], quran[i].1) }
        return quran[i]
    }
    static let duas: [(ar: String, tr: String, en: String)] = [
        ("رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ", "Rabbana atina fid-dunya hasanah wa fil-akhirati hasanah wa qina adhaban-nar (2:201)", "Our Lord, give us good in this world and good in the Hereafter, and protect us from the Fire."),
        ("رَبِّ زِدْنِي عِلْمًا", "Rabbi zidni ilma (20:114)", "My Lord, increase me in knowledge."),
        ("رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً إِنَّكَ أَنتَ الْوَهَّابُ", "Rabbana la tuzigh qulubana ba'da idh hadaytana... (3:8)", "Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself."),
        ("اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ", "Allahumma inni as'alukal-afiyata fid-dunya wal-akhirah (Ibn Majah)", "O Allah, I ask You for well-being in this world and the Hereafter."),
        ("رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ", "Rabbana zalamna anfusana... (7:23)", "Our Lord, we have wronged ourselves; if You do not forgive and have mercy on us, we are lost."),
        ("رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا", "Rabbana hab lana min azwajina wa dhurriyyatina qurrata a'yun... (25:74)", "Our Lord, grant us joy in our spouses and children, and make us leaders of the righteous."),
        ("يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ", "Ya muqallibal-qulub thabbit qalbi ala dinik (Tirmidhi)", "O Turner of hearts, keep my heart firm on Your religion. (Istiqamah)")]
    static let platforms: [Platform] = [
        Platform(id: "yt-short", name: "YouTube Short", spec: "Vertical 9:16, 1080×1920, MP4 (H.264/AAC), up to ~3 min"),
        Platform(id: "yt-video", name: "YouTube Video", spec: "Horizontal 16:9, 1920×1080, MP4, thumbnail 1280×720"),
        Platform(id: "ig-short", name: "Instagram Reel / Short", spec: "Vertical 9:16, 1080×1920, MP4, keep under ~90 s"),
        Platform(id: "ig-slideshow", name: "Instagram Slideshow", spec: "Carousel, 1080×1350 (4:5) images, up to 20 slides"),
        Platform(id: "x-video", name: "Twitter / X Video", spec: "16:9 1280×720 or 1920×1080 (or 1:1), MP4 H.264/AAC, short clips")]
    static let resources: [(String, String, String)] = [
        ("Quran.com", "https://quran.com", "Read, listen, translations, tafsir, word-by-word"),
        ("Quranic Arabic Corpus", "https://corpus.quran.com", "Word frequency & grammar for Quran vocabulary"),
        ("Sunnah.com", "https://sunnah.com", "Hadith collections with grading"),
        ("SeekersGuidance", "https://seekersguidance.org", "Free courses and Q&A"),
        ("IslamQA", "https://islamqa.info", "Fatwa archive")]

    static let vocabRaw = """
    اللّٰه|Allah|God
    رَبّ|Rabb|Lord
    قَالَ|qaala|he said
    إِنَّ|inna|indeed
    مِن|min|from
    فِي|fee|in
    عَلَى|ʿalaa|on
    إِلَى|ilaa|to
    لَا|laa|no / not
    مَا|maa|what / not
    الَّذِي|alladhee|who / which
    هُوَ|huwa|he
    كَانَ|kaana|was
    يَوْم|yawm|day
    نَاس|naas|people
    أَرْض|ard|earth
    سَمَاء|samaa'|sky
    مَاء|maa'|water
    نَار|naar|fire
    جَنَّة|jannah|paradise
    كِتَاب|kitaab|book
    رَسُول|rasool|messenger
    نَبِيّ|nabiyy|prophet
    قَوْم|qawm|people / nation
    عِلْم|ʿilm|knowledge
    حَقّ|haqq|truth
    خَيْر|khayr|good
    شَرّ|sharr|evil
    صَلَاة|salaah|prayer
    زَكَاة|zakaah|charity
    صَبْر|sabr|patience
    رَحْمَة|rahmah|mercy
    نُور|noor|light
    قَلْب|qalb|heart
    نَفْس|nafs|self / soul
    يَد|yad|hand
    عَيْن|ʿayn|eye
    وَجْه|wajh|face
    بَيْت|bayt|house
    مَلِك|malik|king
    مَلَك|malak|angel
    مَوْت|mawt|death
    حَيَاة|hayaah|life
    دُنْيَا|dunyaa|worldly life
    آخِرَة|aakhirah|hereafter
    عَذَاب|ʿadhaab|punishment
    أَجْر|ajr|reward
    ذِكْر|dhikr|remembrance
    دُعَاء|duʿaa'|supplication
    تَوْبَة|tawbah|repentance
    إِيمَان|eemaan|faith
    كُفْر|kufr|disbelief
    مُؤْمِن|mu'min|believer
    مُسْلِم|muslim|one who submits
    عَبْد|ʿabd|servant
    صِرَاط|siraat|path
    هُدَى|hudaa|guidance
    ظُلْم|zulm|injustice
    عَدْل|ʿadl|justice
    سَلَام|salaam|peace
    شُكْر|shukr|gratitude
    رِزْق|rizq|provision
    أَمْر|amr|command / matter
    نَصْر|nasr|victory
    عَظِيم|ʿazeem|great
    كَبِير|kabeer|big
    صَغِير|sagheer|small
    قَرِيب|qareeb|near
    وَاحِد|waahid|one
    رَحِيم|raheem|most merciful
    غَفُور|ghafoor|oft-forgiving
    """
    /// Built-in words + optional ~/workspace/DeenDay/vocab.txt (lines: arabic|transliteration|meaning) to grow to 300–1000.
    static let vocab: [(ar: String, tr: String, en: String)] = {
        var raw = vocabRaw
        let extra = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("workspace/DeenDay/vocab.txt")
        if let t = try? String(contentsOf: extra, encoding: .utf8) { raw += "\n" + t }
        return raw.split(separator: "\n").compactMap { (l) -> (ar: String, tr: String, en: String)? in
            let p = l.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            return p.count == 3 ? (p[0], p[1], p[2]) : nil
        }
    }()
}
