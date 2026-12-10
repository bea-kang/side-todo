import SwiftUI
import SwiftData

struct TodoListView: View {
    let dayKey: String
    @Binding var showHistory: Bool
    @Query private var items: [TodoItem]
    @Query private var doneItems: [TodoItem]

    init(dayKey: String, showHistory: Binding<Bool>) {
        self.dayKey = dayKey
        self._showHistory = showHistory
        let key = dayKey
        _items = Query(
            filter: #Predicate<TodoItem> { $0.dayKey == key && $0.isDone == false },
            sort: [SortDescriptor(\TodoItem.order), SortDescriptor(\TodoItem.createdAt)]
        )
        _doneItems = Query(filter: #Predicate<TodoItem> { $0.dayKey == key && $0.isDone == true })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(items) { item in
                        TodoRow(item: item)
                            .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .top)), removal: .opacity))
                    }
                    if items.isEmpty {
                        Text(doneItems.isEmpty ? "오늘 할 일을 적어보세요" : "다 지웠어요. 수고했어요")
                            .font(.hand(20))
                            .opacity(0.45)
                            .padding(.top, 8)
                    }
                }
                .animation(.smooth(duration: 0.3), value: items.map(\.uid))
            }
            .scrollIndicators(.never)
            .frame(maxHeight: .infinity, alignment: .top)

            if !doneItems.isEmpty {
                Button { showHistory = true } label: {
                    Text("지운 일 \(doneItems.count)개")
                        .font(.hand(17))
                        .opacity(0.5)
                }
                .buttonStyle(.plain)
                .help("완료 기록 보기")
            }
        }
    }
}

struct TodoRow: View {
    let item: TodoItem
    @Environment(\.modelContext) private var context
    @Environment(\.ink) private var ink

    @State private var strike: CGFloat = 0
    @State private var erasing = false
    @State private var isEditing = false
    @State private var draft = ""
    @FocusState private var editorFocused: Bool

    private var seed: UInt64 { item.uid.stableSeed }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Button(action: check) {
                ZStack {
                    PencilStroke(shape: SketchBox(seed: seed), color: ink.color, width: 1.4)
                    PencilStroke(shape: SketchCheck(seed: seed).trim(from: 0, to: strike), color: ink.color, width: 1.8)
                }
                .frame(width: 17, height: 17)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help("완료")

            if isEditing {
                TextField("", text: $draft)
                    .textFieldStyle(.plain)
                    .font(.hand(23))
                    .focused($editorFocused)
                    .onSubmit(commitEdit)
                    .onExitCommand { isEditing = false }
                    .onChange(of: editorFocused) { _, focused in
                        if !focused { commitEdit() }
                    }
            } else {
                Text(item.title)
                    .font(.hand(23))
                    .opacity(0.95)
                    .overlay {
                        PencilStroke(
                            shape: SketchLine(seed: seed, wobble: 1.3, slant: 2).trim(from: 0, to: strike),
                            color: ink.color,
                            width: 2
                        )
                        .frame(height: 10)
                        .padding(.horizontal, -4)
                        .offset(y: 1)
                    }
                    .onTapGesture(count: 2, perform: startEdit)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
        .opacity(erasing ? 0 : 1)
        .blur(radius: erasing ? 4 : 0)
        .offset(x: erasing ? 10 : 0)
        .contentShape(.rect)
        .contextMenu {
            Button("수정") { startEdit() }
            if item.dayKey != DayKey.today {
                Button("오늘로 옮기기") { TodoActions.move([item], to: DayKey.today, in: context) }
            }
            Button("다음 날로 넘기기") {
                TodoActions.move([item], to: DayKey.shift(item.dayKey, by: 1), in: context)
            }
            Divider()
            Button("삭제", role: .destructive) { TodoActions.delete(item, in: context) }
        }
    }

    /// Pencil line draws through, then the row is erased away.
    private func check() {
        guard strike == 0 else { return }
        withAnimation(.easeOut(duration: 0.45)) { strike = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(850))
            withAnimation(.easeIn(duration: 0.45)) { erasing = true }
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation(.smooth) { TodoActions.complete(item, in: context) }
        }
    }

    private func startEdit() {
        draft = item.title
        isEditing = true
        editorFocused = true
    }

    private func commitEdit() {
        guard isEditing else { return }
        TodoActions.rename(item, to: draft, in: context)
        isEditing = false
    }
}

struct AddTodoField: View {
    let dayKey: String
    @Environment(\.modelContext) private var context
    @Environment(\.ink) private var ink
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 17)
                    .opacity(0.6)
                TextField("", text: $text, prompt: Text("할 일 적기").foregroundStyle(ink.color.opacity(0.4)))
                    .textFieldStyle(.plain)
                    .font(.hand(23))
                    .focused($focused)
                    .onSubmit(add)
            }
            PencilStroke(shape: SketchLine(seed: 7, wobble: 0.8, segments: 8), color: ink.color.opacity(0.4), width: 1)
                .frame(height: 6)
        }
    }

    private func add() {
        withAnimation(.smooth) { TodoActions.add(text, to: dayKey, in: context) }
        text = ""
        focused = true
    }
}
