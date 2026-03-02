import WidgetKit

struct UsageSummaryProvider: TimelineProvider {
    private let store = AppGroupStore.shared

    func placeholder(in context: Context) -> UsageSummaryEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (UsageSummaryEntry) -> Void) {
        completion(buildEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<UsageSummaryEntry>) -> Void) {
        let entry = buildEntry()
        let nextUpdate = Date().addingTimeInterval(Constants.widgetRefreshInterval)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func buildEntry() -> UsageSummaryEntry {
        if let summary = store.cachedUsageSummary() {
            return UsageSummaryEntry(
                date: .now,
                totalAgents: summary.totalAgents,
                runningAgents: summary.runningAgents,
                finishedAgents: summary.finishedAgents,
                failedAgents: summary.failedAgents,
                isPlaceholder: false
            )
        }
        // Fallback to agent cache
        let agents = store.cachedAgents()
        return UsageSummaryEntry(
            date: .now,
            totalAgents: agents.count,
            runningAgents: agents.filter { $0.status == .running }.count,
            finishedAgents: agents.filter { $0.status == .finished }.count,
            failedAgents: agents.filter { $0.status == .failed }.count,
            isPlaceholder: false
        )
    }
}
