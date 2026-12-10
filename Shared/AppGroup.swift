import Foundation

enum AppGroup {
    /// Filled from the APP_GROUP_ID build setting through Info.plist.
    static let id: String = (Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String) ?? ""

    /// Settings shared by the app and the widget.
    static let defaults: UserDefaults = {
        guard !id.isEmpty, let shared = UserDefaults(suiteName: id) else { return .standard }
        return shared
    }()
}
