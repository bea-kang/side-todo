import SwiftUI
import WidgetKit

@main
struct SideTodoWidgetBundle: WidgetBundle {
    init() {
        HandFont.register()
    }

    var body: some Widget {
        TodayWidget()
    }
}
