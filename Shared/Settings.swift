import SwiftUI

/// Only two ink colors: white or black.
enum Ink: String, CaseIterable, Identifiable {
    case white, black
    var id: String { rawValue }

    var color: Color { self == .white ? .white : .black }
    /// White ink reads best on a dark glass, black ink on a light glass.
    var scheme: ColorScheme { self == .white ? .dark : .light }
    var label: LocalizedStringKey { self == .white ? "흰색" : "검정" }
}

enum QuoteLanguage: String, CaseIterable, Identifiable {
    case korean, english, both
    var id: String { rawValue }
    var label: LocalizedStringKey {
        switch self {
        case .korean: "한국어"
        case .english: "English"
        case .both: "둘 다"
        }
    }
}

enum SettingsKey {
    static let ink = "ink"
    static let alwaysOnTop = "alwaysOnTop"
    static let showQuote = "showQuote"
    static let quoteLanguage = "quoteLanguage"
}

extension EnvironmentValues {
    @Entry var ink: Ink = .white
}
