import WidgetKit

struct AgentCountProvider: TimelineProvider {
    private let store = AppGroupStore.shared

    func placeholder(in context: Context) -> AgentCountEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (AgentCountEntry) -> Void) {
        let agents = store.cachedAgents()
        let running = agents.filter { $0.status.isActive }
        completion(AgentCountEntry(
            date: .now,
            runningCount: running.count,
            totalCount: agents.count,
            isPlaceholder: false
        ))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AgentCountEntry>) -> Void) {
        let agents = store.cachedAgents()
        let running = agents.filter { $0.status.isActive }
        let entry = AgentCountEntry(
            date: .now,
            runningCount: running.count,
            totalCount: agents.count,
            isPlaceholder: false
        )

        // Refresh more frequently when agents are active
        let interval: TimeInterval = running.isEmpty
            ? Constants.widgetRefreshInterval
            : Constants.widgetActiveRefreshInterval
        let nextUpdate = Date().addingTimeInterval(interval)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}
