import Foundation
import WidgetKit

final class WidgetDataService {
    private let store: AppGroupStore

    init(store: AppGroupStore = .shared) {
        self.store = store
    }

    func syncAgents(_ agents: [Agent]) {
        store.cacheAgents(agents)
        WidgetCenter.shared.reloadTimelines(ofKind: "AgentCountWidget")
        WidgetCenter.shared.reloadTimelines(ofKind: "RecentAgentsWidget")
    }

    func syncUsage(agents: [Agent]) {
        let running = agents.filter { $0.status == .running }.count
        let finished = agents.filter { $0.status == .finished }.count
        let failed = agents.filter { $0.status == .failed }.count

        let snapshot = UsageSummarySnapshot(
            totalAgents: agents.count,
            runningAgents: running,
            finishedAgents: finished,
            failedAgents: failed,
            modelBreakdown: [:],
            snapshotDate: Date()
        )
        store.cacheUsageSummary(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: "UsageSummaryWidget")
    }
}
