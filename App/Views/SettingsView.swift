import SwiftUI

struct SettingsView: View {
    @AppStorage(SettingsKey.ink, store: AppGroup.defaults) private var ink: Ink = .white
    @AppStorage(SettingsKey.alwaysOnTop, store: AppGroup.defaults) private var alwaysOnTop = true
    @AppStorage(SettingsKey.showQuote, store: AppGroup.defaults) private var showQuote = true
    @AppStorage(SettingsKey.quoteLanguage, store: AppGroup.defaults) private var quoteLanguage: QuoteLanguage = .both

    var body: some View {
        Form {
            Picker("잉크 색", selection: $ink) {
                ForEach(Ink.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)

            Toggle("항상 위에 띄우기", isOn: $alwaysOnTop)

            Toggle("하루 한 마디 보이기", isOn: $showQuote)
            Picker("한 마디 언어", selection: $quoteLanguage) {
                ForEach(QuoteLanguage.allCases) { Text($0.label).tag($0) }
            }
            .disabled(!showQuote)
        }
        .formStyle(.grouped)
        .frame(width: 380)
        .fixedSize()
    }
}
