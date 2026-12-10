import SwiftUI
import AppKit

struct MenuBarMenu: View {
    @Environment(\.openWindow) private var openWindow
    @AppStorage(SettingsKey.alwaysOnTop, store: AppGroup.defaults) private var alwaysOnTop = true

    var body: some View {
        Button("Side Todo 열기") {
            NSApp.activate()
            openWindow(id: "main")
        }
        Toggle("항상 위에 띄우기", isOn: $alwaysOnTop)
        Divider()
        SettingsLink { Text("설정...") }
        Button("종료") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
