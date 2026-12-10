import Foundation

enum DayKey {
    private static func formatter() -> DateFormatter {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }

    static func key(for date: Date) -> String { formatter().string(from: date) }
    static func date(from key: String) -> Date { formatter().date(from: key) ?? .now }
    static var today: String { key(for: .now) }

    static func shift(_ key: String, by days: Int) -> String {
        let base = date(from: key)
        return self.key(for: Calendar.current.date(byAdding: .day, value: days, to: base) ?? base)
    }

    /// "12월 9일" style title, following the system language.
    static func title(_ key: String) -> String {
        date(from: key).formatted(.dateTime.month(.wide).day())
    }

    /// "수요일" or "오늘 수요일".
    static func subtitle(_ key: String) -> String {
        let weekday = date(from: key).formatted(.dateTime.weekday(.wide))
        switch key {
        case today: return String(localized: "오늘") + " " + weekday
        case shift(today, by: -1): return String(localized: "어제") + " " + weekday
        case shift(today, by: 1): return String(localized: "내일") + " " + weekday
        default:
            let year = date(from: key).formatted(.dateTime.year())
            return weekday + ", " + year
        }
    }
}
