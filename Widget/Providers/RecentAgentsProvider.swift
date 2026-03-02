import WidgetKit

struct RecentAgentsProvider: TimelineProvider {
    private let store = AppGroupStore.shared

    func placeholder(in context: Context) -> RecentAgentsEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (RecentAgentsEntry) -> Void) {
        completion(buildEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RecentAgentsEntry>) -> Void) {
        let entry = buildEntry()
        let hasActive = store.cachedAgents().contains { $0.status.isActive }
        let interval: TimeInterval = hasActive
            ? Constants.widgetActiveRefreshInterval
            : Constants.widgetRefreshInterval
        let nextUpdate = Date().addingTimeInterval(interval)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func buildEntry() -> RecentAgentsEntry {
        let agents = store.cachedAgents()
        // Show up to 4 agents, prioritizing active ones
        let sorted = agents.sorted { a, b in
            if a.status.isActive && !b.status.isActive { return true }
            if !a.status.isActive && b.status.isActive { return false }
            return (a.createdDate ?? .distantPast) > (b.createdDate ?? .distantPast)
        }
        let snapshots = Array(sorted.prefix(4)).map { agent in
            AgentSnapshot(
                name: agent.name,
                status: agent.status.rawValue,
                repoName: agent.repositoryName
            )
        }
        return RecentAgentsEntry(date: .now, agents: snapshots, isPlaceholder: false)
    }
}
