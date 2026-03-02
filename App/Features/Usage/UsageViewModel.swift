import Foundation
import Observation

@Observable
final class UsageViewModel {
    private let apiClient: CursorAPIClientProtocol
    private let appGroupStore: AppGroupStore

    var userInfo: APIKeyInfo?
    var agents: [Agent] = []
    var isLoading = false
    var error: String?

    var totalAgents: Int { agents.count }
    var runningAgents: Int { agents.filter { $0.status == .running }.count }
    var creatingAgents: Int { agents.filter { $0.status == .creating }.count }
    var finishedAgents: Int { agents.filter { $0.status == .finished }.count }
    var failedAgents: Int { agents.filter { $0.status == .failed }.count }

    var modelBreakdown: [(model: String, count: Int)] {
        // We don't have model info per-agent from the list API, but we track what we can
        // Group by status as a proxy for activity
        []
    }

    var activeAgents: Int { runningAgents + creatingAgents }

    init(apiClient: CursorAPIClientProtocol, appGroupStore: AppGroupStore) {
        self.apiClient = apiClient
        self.appGroupStore = appGroupStore
    }

    func load() async {
        isLoading = true
        error = nil
        do {
            async let userResult: APIKeyInfo = apiClient.send(.me)
            async let agentsResult: AgentListResponse = apiClient.send(.listAgents(limit: 100))

            let (user, agentList) = try await (userResult, agentsResult)
            userInfo = user
            agents = agentList.agents

            // Update widget usage cache
            let snapshot = UsageSummarySnapshot(
                totalAgents: agents.count,
                runningAgents: runningAgents,
                finishedAgents: finishedAgents,
                failedAgents: failedAgents,
                modelBreakdown: [:],
                snapshotDate: Date()
            )
            appGroupStore.cacheUsageSummary(snapshot)
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}
