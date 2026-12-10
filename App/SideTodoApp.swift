import SwiftUI
import SwiftData

@main
struct SideTodoApp: App {
    @State private var store = StoreHolder()

    init() {
        HandFont.register()
    }

    var body: some Scene {
        Window("Side Todo", id: "main") {
            RootView()
                .modelContainer(store.container)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .windowBackgroundDragBehavior(.enabled)
        .defaultSize(width: 360, height: 580)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }

        Settings {
            SettingsView()
        }

        MenuBarExtra("Side Todo", systemImage: "checklist") {
            MenuBarMenu()
        }
    }
}

/// Owns the SwiftData container. When the widget changes the store from another
/// process, the container is reopened so every @Query reads fresh data.
@Observable
@MainActor
final class StoreHolder {
    private(set) var container: ModelContainer
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    init() {
        container = SharedStore.makeContainer()
        StoreSignal.startObserving()
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: StoreSignal.didChange, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.reload() }
        })
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.reload() }
        })
    }

    func reload() {
        container = SharedStore.makeContainer()
    }
}
