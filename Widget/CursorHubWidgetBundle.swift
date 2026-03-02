import SwiftUI
import WidgetKit

@main
struct CursorHubWidgetBundle: WidgetBundle {
    var body: some Widget {
        AgentCountWidget()
        RecentAgentsWidget()
        UsageSummaryWidget()
        AgentLiveActivity()
    }
}
