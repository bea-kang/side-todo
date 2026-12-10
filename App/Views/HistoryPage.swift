import SwiftUI
import SwiftData

/// Completed items, newest day first. Items can be restored or deleted.
struct HistoryPage: View {
    @Binding var isPresented: Bool
    @Query(filter: #Predicate<TodoItem> { $0.isDone == true }) private var done: [TodoItem]
    @Environment(\.modelContext) private var context
    @Environment(\.ink) private var ink

    private var groups: [(key: String, items: [TodoItem])] {
        let byDay = Dictionary(grouping: done) { (item: TodoItem) in item.dayKey }
        let keys = byDay.keys.sorted(by: >)
        return keys.map { key in
            let items = (byDay[key] ?? []).sorted { (a: TodoItem, b: TodoItem) in
                (a.completedAt ?? a.createdAt) > (b.completedAt ?? b.createdAt)
            }
            return (key: key, items: items)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { isPresented = false } label: {
                    Image(systemName: "chevron.left")
                }
                .keyboardShortcut(.escape, modifiers: [])
                .help("돌아가기")
                Text("완료 기록").font(.hand(32))
                Spacer()
                Text("\(done.count)").font(.hand(20)).opacity(0.5)
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .medium))

            SketchDivider(seed: 99)

            if done.isEmpty {
                Text("아직 지운 일이 없어요")
                    .font(.hand(20))
                    .opacity(0.45)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        ForEach(groups, id: \.key) { group in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(DayKey.title(group.key))  \(DayKey.subtitle(group.key))")
                                    .font(.hand(18))
                                    .opacity(0.55)
                                ForEach(group.items) { item in
                                    HistoryRow(item: item)
                                }
                            }
                        }
                    }
                }
                .scrollIndicators(.never)
            }
        }
    }
}

private struct HistoryRow: View {
    let item: TodoItem
    @Environment(\.modelContext) private var context
    @Environment(\.ink) private var ink

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                PencilStroke(shape: SketchBox(seed: item.uid.stableSeed), color: ink.color, width: 1.2)
                PencilStroke(shape: SketchCheck(seed: item.uid.stableSeed), color: ink.color, width: 1.6)
            }
            .frame(width: 15, height: 15)
            Text(item.title)
                .font(.hand(21))
                .overlay {
                    PencilStroke(shape: SketchLine(seed: item.uid.stableSeed, wobble: 1.2, slant: 2), color: ink.color, width: 1.6)
                        .frame(height: 10)
                        .padding(.horizontal, -3)
                }
            Spacer(minLength: 0)
        }
        .opacity(0.6)
        .contentShape(.rect)
        .contextMenu {
            Button("되돌리기") { withAnimation { TodoActions.restore(item, in: context) } }
            Divider()
            Button("삭제", role: .destructive) { withAnimation { TodoActions.delete(item, in: context) } }
        }
    }
}
