import AppIntents
import SwiftData
import WidgetKit

/// Runs when a checkbox is tapped in the widget.
struct CompleteTodoIntent: AppIntent {
    static let title: LocalizedStringResource = "할 일 완료"
    static let isDiscoverable: Bool = false

    @Parameter(title: "ID")
    var itemID: String

    init() {}

    init(itemID: String) {
        self.itemID = itemID
    }

    func perform() async throws -> some IntentResult {
        let context = ModelContext(SharedStore.shared)
        let target = itemID
        var descriptor = FetchDescriptor<TodoItem>(predicate: #Predicate { $0.uid == target })
        descriptor.fetchLimit = 1
        if let item = try context.fetch(descriptor).first {
            item.isDone = true
            item.completedAt = .now
            try context.save()
        }
        StoreSignal.post()
        return .result()
    }
}
