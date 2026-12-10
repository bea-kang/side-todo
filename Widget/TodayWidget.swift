import SwiftUI
import SwiftData
import WidgetKit
import AppIntents

struct TodoSnapshot: Identifiable, Hashable {
    let id: String
    let title: String
}

struct TodayEntry: TimelineEntry {
    let date: Date
    let dayKey: String
    let items: [TodoSnapshot]
    let doneCount: Int
    let quote: DailyQuote
    let ink: Ink
    let showQuote: Bool
    let quoteLanguage: QuoteLanguage

    static var sample: TodayEntry {
        let key = DayKey.today
        return TodayEntry(
            date: .now,
            dayKey: key,
            items: [
                TodoSnapshot(id: "1", title: "기획서 마무리"),
                TodoSnapshot(id: "2", title: "운동 30분"),
                TodoSnapshot(id: "3", title: "책 10쪽 읽기")
            ],
            doneCount: 2,
            quote: Quotes.forDay(key),
            ink: .white,
            showQuote: true,
            quoteLanguage: .korean
        )
    }
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(context.isPreview ? .sample : Self.makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let entry = Self.makeEntry()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: .now)) ?? .now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(tomorrow)))
    }

    static func makeEntry(date: Date = .now) -> TodayEntry {
        let key = DayKey.key(for: date)
        let context = ModelContext(SharedStore.shared)

        let open = FetchDescriptor<TodoItem>(
            predicate: #Predicate { $0.dayKey == key && $0.isDone == false },
            sortBy: [SortDescriptor(\TodoItem.order), SortDescriptor(\TodoItem.createdAt)]
        )
        let done = FetchDescriptor<TodoItem>(predicate: #Predicate { $0.dayKey == key && $0.isDone == true })

        let items = ((try? context.fetch(open)) ?? []).map { TodoSnapshot(id: $0.uid, title: $0.title) }
        let doneCount = (try? context.fetchCount(done)) ?? 0

        let defaults = AppGroup.defaults
        let ink = Ink(rawValue: defaults.string(forKey: SettingsKey.ink) ?? "") ?? .white
        let showQuote = defaults.object(forKey: SettingsKey.showQuote) as? Bool ?? true
        let language = QuoteLanguage(rawValue: defaults.string(forKey: SettingsKey.quoteLanguage) ?? "") ?? .both

        return TodayEntry(
            date: date,
            dayKey: key,
            items: items,
            doneCount: doneCount,
            quote: Quotes.forDay(key),
            ink: ink,
            showQuote: showQuote,
            quoteLanguage: language
        )
    }
}

struct TodayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

    private var maxItems: Int {
        switch family {
        case .systemSmall: 3
        case .systemMedium: 3
        case .systemLarge: 9
        default: 3
        }
    }

    private var quoteText: String {
        switch entry.quoteLanguage {
        case .english: entry.quote.en
        default: entry.quote.ko
        }
    }

    var body: some View {
        let ink = entry.ink.color
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(DayKey.title(entry.dayKey))
                    .font(.hand(family == .systemSmall ? 22 : 26))
                Spacer(minLength: 4)
                if entry.doneCount > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "checkmark").font(.system(size: 9, weight: .bold))
                        Text("\(entry.doneCount)").font(.hand(17))
                    }
                    .opacity(0.55)
                }
            }

            if entry.showQuote && family != .systemSmall {
                Text(quoteText)
                    .font(.hand(16))
                    .lineLimit(1)
                    .opacity(0.7)
            }

            PencilStroke(shape: SketchLine(seed: entry.dayKey.stableSeed, wobble: 0.8, segments: 7), color: ink.opacity(0.45), width: 1)
                .frame(height: 5)

            if entry.items.isEmpty {
                Spacer(minLength: 0)
                Text(entry.doneCount > 0 ? "다 지웠어요" : "할 일이 없어요")
                    .font(.hand(19))
                    .opacity(0.5)
                Spacer(minLength: 0)
            } else {
                ForEach(entry.items.prefix(maxItems)) { item in
                    Button(intent: CompleteTodoIntent(itemID: item.id)) {
                        HStack(spacing: 7) {
                            PencilStroke(shape: SketchBox(seed: item.id.stableSeed), color: ink, width: 1.2)
                                .frame(width: 13, height: 13)
                            Text(item.title)
                                .font(.hand(family == .systemSmall ? 18 : 20))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
                if entry.items.count > maxItems {
                    Text("+\(entry.items.count - maxItems)")
                        .font(.hand(16))
                        .opacity(0.5)
                }
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(ink)
        .environment(\.ink, entry.ink)
        .environment(\.colorScheme, entry.ink.scheme)
        .containerBackground(for: .widget) {
            entry.ink == .white ? Color.black.opacity(0.35) : Color.white.opacity(0.45)
        }
    }
}

struct TodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SideTodoToday", provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("오늘의 할 일")
        .description("오늘 할 일과 하루 한 마디를 보여줘요. 체크하면 바로 지워져요.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
