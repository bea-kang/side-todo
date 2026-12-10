import Foundation
import SwiftData

enum SharedStore {
    static let schema = Schema([TodoItem.self])

    /// Used by the widget and by intents.
    static let shared: ModelContainer = makeContainer()

    /// Local only for now. To turn on iCloud sync later, switch `cloudKitDatabase`
    /// to `.automatic` and add the iCloud capability.
    static func makeContainer() -> ModelContainer {
        if !AppGroup.id.isEmpty {
            let grouped = ModelConfiguration(
                "SideTodo",
                schema: schema,
                groupContainer: .identifier(AppGroup.id),
                cloudKitDatabase: .none
            )
            if let container = try? ModelContainer(for: schema, configurations: [grouped]) {
                return container
            }
        }
        // Fallback: app-private store (the widget will not see it).
        let local = ModelConfiguration("SideTodo", schema: schema, groupContainer: .none, cloudKitDatabase: .none)
        do {
            return try ModelContainer(for: schema, configurations: [local])
        } catch {
            fatalError("Could not open the Side Todo store: \(error)")
        }
    }
}

/// Cross-process "the store changed" ping, so the app refreshes after a widget tap.
enum StoreSignal {
    static let didChange = Notification.Name("SideTodoStoreDidChange")

    private static var darwinName: CFString {
        let prefix = AppGroup.id.isEmpty ? "sidetodo" : AppGroup.id
        return "\(prefix).store-changed" as CFString
    }

    private final class Token {}
    private static let token = Token()

    static func post() {
        CFNotificationCenterPostNotification(
            CFNotificationCenterGetDarwinNotifyCenter(),
            CFNotificationName(darwinName),
            nil, nil, true
        )
    }

    static func startObserving() {
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(token).toOpaque(),
            { _, _, _, _, _ in
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: StoreSignal.didChange, object: nil)
                }
            },
            darwinName,
            nil,
            .deliverImmediately
        )
    }
}
