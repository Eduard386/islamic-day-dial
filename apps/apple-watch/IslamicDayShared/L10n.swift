import Foundation

enum AppLanguage {
    static let supported = ["ar", "tr", "id", "ms", "fa", "ur", "bn", "fr", "ru"]

    static var code: String {
        for tag in Locale.preferredLanguages {
            let base = tag.split(separator: "-").first.map(String.init)?.lowercased() ?? "en"
            if base == "en" { return "en" }
            if supported.contains(base) { return base }
        }
        return "en"
    }

    static var isRightToLeft: Bool { code == "ar" || code == "ur" || code == "fa" }
}

enum L10n {
    static func t(_ key: String) -> String {
        localized[key] ?? english[key] ?? key
    }

    /// Sector, Eid, and white-day names. The argument stays the English title used by the dial.
    static func sectorProse(_ name: String) -> String {
        guard let key = sectorKeys[name] else { return name }
        let value = t(key)
        return value == key ? name : value
    }

    /// Day and month in the dial hole. English keeps the existing Latin month names.
    static func holeDateLine(day: Int, monthNumber: Int) -> String {
        let month = hijriMonthName(index: monthNumber - 1)
        return uppercasedLabel("\(day) \(month)")
    }

    static func eidHoleTitle(monthNumber: Int, day: Int) -> String {
        if monthNumber == 10 && day == 1 { return sectorRing("Eid al-Fitr") }
        if monthNumber == 12 && day == 10 { return sectorRing("Eid al-Adha") }
        return ""
    }

    /// Long month names use the smaller hole size. Thirteen letters matches the English Rabi and Jumada names.
    static func monthNeedsCompact(monthNumber: Int) -> Bool {
        hijriMonthName(index: monthNumber - 1).count >= 13
    }

    static func uppercasedLabel(_ text: String) -> String {
        if AppLanguage.isRightToLeft || AppLanguage.code == "bn" { return text }
        let identifier = AppLanguage.code == "en" ? "en" : AppLanguage.code
        return text.uppercased(with: Locale(identifier: identifier))
    }

    /// Month list on the Hijri page. Index 0 is Muharram.
    static func hijriMonthName(index: Int) -> String {
        t("month.\(index + 1)")
    }

    /// Longer phrases first, so a grade is not partly rewritten as a collection name.
    static func localizeSourceLine(_ source: String) -> String {
        let phrases = [
            ("Sahih (Al-Albani)", "source.sahihAlbani"),
            ("Sunan Abi Dawud", "source.abudawud"),
            ("Sahih al-Bukhari", "source.bukhari"),
            ("Jami` at-Tirmidhi", "source.tirmidhi"),
            ("Sunan an-Nasa'i", "source.nasai"),
            ("Sahih Muslim", "source.muslim"),
            ("Hadith", "source.hadith"),
            ("Hasan", "source.hasan"),
        ]
        return phrases.reduce(source) { text, item in
            text.replacingOccurrences(of: item.0, with: t(item.1))
        }
    }

    /// Capital form for the ring. Turkish dotted İ is uppercased with a Turkish locale.
    static func sectorRing(_ name: String) -> String {
        uppercasedLabel(sectorProse(name))
    }

    private static let sectorKeys = [
        "Fajr": "sector.fajr",
        "Shuruq": "sector.shuruq",
        "Duha": "sector.duha",
        "Istiwa": "sector.istiwa",
        "Dhuhr": "sector.dhuhr",
        "Asr": "sector.asr",
        "Maghrib": "sector.maghrib",
        "Isha": "sector.isha",
        "Last 3rd": "sector.lastThird",
        "Jumu'ah": "sector.jumuah",
        "Eid al-Fitr": "sector.eidFitr",
        "Eid al-Adha": "sector.eidAdha",
        "EID AL-FITR": "sector.eidFitr",
        "EID AL-ADHA": "sector.eidAdha",
        "Ayyam al-Bid": "sector.ayyamAlBid",
    ]

    private static let english = load("ui-en")
    private static let localized: [String: String] = {
        let code = AppLanguage.code
        if code == "en" { return english }
        let table = load("ui-\(code)")
        return table.isEmpty ? english : table
    }()

    private static func load(_ name: String) -> [String: String] {
        guard
            let url = Bundle(for: BundleToken.self).url(forResource: name, withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: String]
        else {
            return [:]
        }
        return object
    }
}

enum Scripture {
    struct Passage {
        let text: String
        let notes: String
        let credit: String
    }

    static func translation(id: String, fallback: String) -> String? {
        let text = display(id: id, fallback: fallback)
        return text.isEmpty ? nil : text
    }

    static func display(id: String, fallback: String) -> String {
        // The Arabic matn is already on screen. A second line would only repeat it.
        if AppLanguage.code == "ar" { return "" }
        guard AppLanguage.code != "en", let passage = passage(id) else { return fallback }
        return [passage.text, passage.notes]
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    private static func passage(_ id: String) -> Passage? {
        let table = load(AppLanguage.code)
        guard
            let raw = table[id] as? [String: String],
            let text = raw["text"],
            !text.isEmpty
        else {
            return nil
        }
        return Passage(text: text, notes: raw["notes"] ?? "", credit: raw["credit"] ?? "")
    }

    private static func load(_ code: String) -> [String: Any] {
        guard
            let url = Bundle(for: BundleToken.self).url(forResource: "scripture-\(code)", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return [:]
        }
        return object
    }
}

private final class BundleToken {}
