import Foundation
import SwiftData

/// One todo line on a given day.
/// Every property has a default and nothing is marked unique, so the same model
/// can be synced with CloudKit later without a migration.
@Model
final class TodoItem {
    var uid: String = UUID().uuidString
    var title: String = ""
    /// "yyyy-MM-dd" in the user's local calendar.
    var dayKey: String = ""
    var isDone: Bool = false
    var completedAt: Date?
    var createdAt: Date = Date.now
    var order: Double = 0

    init(title: String, dayKey: String) {
        self.uid = UUID().uuidString
        self.title = title
        self.dayKey = dayKey
        self.isDone = false
        self.completedAt = nil
        self.createdAt = .now
        self.order = Date.now.timeIntervalSinceReferenceDate
    }
}
