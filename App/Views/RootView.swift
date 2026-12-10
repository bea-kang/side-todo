import SwiftUI
import WidgetKit

struct RootView: View {
    @AppStorage(SettingsKey.ink, store: AppGroup.defaults) private var ink: Ink = .white
    @AppStorage(SettingsKey.alwaysOnTop, store: AppGroup.defaults) private var alwaysOnTop = true
    @AppStorage(SettingsKey.showQuote, store: AppGroup.defaults) private var showQuote = true
    @AppStorage(SettingsKey.quoteLanguage, store: AppGroup.defaults) private var quoteLanguage: QuoteLanguage = .both

    @State private var dayKey = DayKey.today
    @State private var todayKey = DayKey.today
    @State private var showHistory = false

    var body: some View {
        ZStack {
            if showHistory {
                HistoryPage(isPresented: $showHistory)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                DayPage(dayKey: $dayKey, showHistory: $showHistory)
                    .transition(.opacity.combined(with: .move(edge: .leading)))
            }
        }
        .animation(.smooth(duration: 0.3), value: showHistory)
        .padding(20)
        .frame(minWidth: 300, minHeight: 420)
        .foregroundStyle(ink.color)
        .tint(ink.color)
        .environment(\.ink, ink)
        .glassEffect(.regular, in: .rect(cornerRadius: 26))
        .environment(\.colorScheme, ink.scheme)
        .background(WindowConfigurator(alwaysOnTop: alwaysOnTop))
        .containerBackground(.clear, for: .window)
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            // Follow the calendar if the user was looking at "today".
            if dayKey == todayKey { dayKey = DayKey.today }
            todayKey = DayKey.today
        }
        .onChange(of: ink) { WidgetCenter.shared.reloadAllTimelines() }
        .onChange(of: showQuote) { WidgetCenter.shared.reloadAllTimelines() }
        .onChange(of: quoteLanguage) { WidgetCenter.shared.reloadAllTimelines() }
    }
}
