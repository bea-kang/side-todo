import SwiftUI
import SwiftData

struct DayPage: View {
    @Binding var dayKey: String
    @Binding var showHistory: Bool
    @AppStorage(SettingsKey.showQuote, store: AppGroup.defaults) private var showQuote = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            DayHeader(dayKey: $dayKey, showHistory: $showHistory)
            if showQuote {
                QuoteView(dayKey: dayKey)
            }
            SketchDivider(seed: dayKey.stableSeed)
            if dayKey == DayKey.today {
                CarryOverBanner(todayKey: dayKey)
            }
            TodoListView(dayKey: dayKey, showHistory: $showHistory)
                .id(dayKey)
                .transition(.opacity)
            AddTodoField(dayKey: dayKey)
        }
        .animation(.smooth(duration: 0.25), value: dayKey)
    }
}

struct DayHeader: View {
    @Binding var dayKey: String
    @Binding var showHistory: Bool

    @AppStorage(SettingsKey.ink, store: AppGroup.defaults) private var ink: Ink = .white
    @AppStorage(SettingsKey.alwaysOnTop, store: AppGroup.defaults) private var alwaysOnTop = true
    @AppStorage(SettingsKey.showQuote, store: AppGroup.defaults) private var showQuote = true
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            VStack(alignment: .leading, spacing: -4) {
                Text(DayKey.title(dayKey))
                    .font(.hand(34))
                Text(DayKey.subtitle(dayKey))
                    .font(.hand(18))
                    .opacity(0.6)
            }
            Spacer()

            if dayKey != DayKey.today {
                Button("오늘") { dayKey = DayKey.today }
                    .font(.hand(18))
                    .keyboardShortcut("t", modifiers: .command)
                    .help("오늘로 이동 (⌘T)")
            }
            Button { dayKey = DayKey.shift(dayKey, by: -1) } label: {
                Image(systemName: "chevron.left")
            }
            .keyboardShortcut(.leftArrow, modifiers: .command)
            .help("이전 날 (⌘←)")

            Button { dayKey = DayKey.shift(dayKey, by: 1) } label: {
                Image(systemName: "chevron.right")
            }
            .keyboardShortcut(.rightArrow, modifiers: .command)
            .help("다음 날 (⌘→)")

            Menu {
                Button("완료 기록") { showHistory = true }
                    .keyboardShortcut("h", modifiers: [.command, .shift])
                Divider()
                Picker("잉크 색", selection: $ink) {
                    ForEach(Ink.allCases) { Text($0.label).tag($0) }
                }
                Toggle("항상 위에 띄우기", isOn: $alwaysOnTop)
                Toggle("하루 한 마디", isOn: $showQuote)
                Divider()
                SettingsLink { Text("설정...") }
                Button("창 닫기") { dismissWindow(id: "main") }
                    .keyboardShortcut("w", modifiers: .command)
            } label: {
                Image(systemName: "ellipsis")
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .buttonStyle(.plain)
        .font(.system(size: 13, weight: .medium))
    }
}

struct QuoteView: View {
    let dayKey: String
    @AppStorage(SettingsKey.quoteLanguage, store: AppGroup.defaults) private var language: QuoteLanguage = .both

    var body: some View {
        let quote = Quotes.forDay(dayKey)
        VStack(alignment: .leading, spacing: 0) {
            if language != .english {
                Text(quote.ko).font(.hand(20))
            }
            if language != .korean {
                Text(quote.en)
                    .font(.hand(language == .both ? 16 : 20))
                    .opacity(language == .both ? 0.65 : 1)
            }
        }
        .opacity(0.85)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Shown on today's page when earlier days still have open items.
struct CarryOverBanner: View {
    let todayKey: String
    @Query(filter: #Predicate<TodoItem> { $0.isDone == false }) private var pending: [TodoItem]
    @Environment(\.modelContext) private var context

    private var leftovers: [TodoItem] { pending.filter { $0.dayKey < todayKey } }

    var body: some View {
        if !leftovers.isEmpty {
            Button {
                withAnimation(.smooth) { TodoActions.move(leftovers, to: todayKey, in: context) }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 12, weight: .semibold))
                    Text("지난 할 일 \(leftovers.count)개 가져오기")
                        .font(.hand(19))
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .capsule)
            .help("못 끝낸 일을 오늘로 옮겨요")
        }
    }
}
