import Foundation
import SwiftData
import WidgetKit

/// Every write goes through here so the widget is refreshed after each change.
@MainActor
enum TodoActions {
    static func add(_ title: String, to dayKey: String, in context: ModelContext) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(TodoItem(title: trimmed, dayKey: dayKey))
        commit(context)
    }

    static func complete(_ item: TodoItem, in context: ModelContext) {
        item.isDone = true
        item.completedAt = .now
        commit(context)
    }

    static func restore(_ item: TodoItem, in context: ModelContext) {
        item.isDone = false
        item.completedAt = nil
        commit(context)
    }

    static func rename(_ item: TodoItem, to title: String, in context: ModelContext) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != item.title else { return }
        item.title = trimmed
        commit(context)
    }

    /// Manual carry-over: nothing moves unless the user asks.
    static func move(_ items: [TodoItem], to dayKey: String, in context: ModelContext) {
        guard !items.isEmpty else { return }
        for item in items {
            item.dayKey = dayKey
            item.order = Date.now.timeIntervalSinceReferenceDate
        }
        commit(context)
    }

    static func delete(_ item: TodoItem, in context: ModelContext) {
        context.delete(item)
        commit(context)
    }

    private static func commit(_ context: ModelContext) {
        try? context.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
