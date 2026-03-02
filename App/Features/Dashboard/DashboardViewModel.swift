import Foundation
import Observation
import WidgetKit

@Observable
final class DashboardViewModel {
    private let apiClient: CursorAPIClientProtocol
    private let appGroupStore: AppGroupStore

    var agents: [Agent] = []
    var isLoading = false
    var isLoadingMore = false
    var error: String?
    var selectedFilter: AgentStatus?

    private var nextCursor: String?
    private var refreshTask: Task<Void, Never>?

    var filteredAgents: [Agent] {
        guard let filter = selectedFilter else { return agents }
        return agents.filter { $0.status == filter }
    }

    var hasRunningAgents: Bool {
        agents.contains { $0.status.isActive }
    }

    init(apiClient: CursorAPIClientProtocol, appGroupStore: AppGroupStore) {
        self.apiClient = apiClient
        self.appGroupStore = appGroupStore
    }

    func loadAgents() async {
        isLoading = true
        error = nil
        do {
            let response: AgentListResponse = try await apiClient.send(
                .listAgents(limit: 50)
            )
            agents = response.agents
            nextCursor = response.nextCursor
            syncToWidgets()
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func loadMore() async {
        guard let cursor = nextCursor, !isLoadingMore else { return }
        isLoadingMore = true
        do {
            let response: AgentListResponse = try await apiClient.send(
                .listAgents(limit: 50, cursor: cursor)
            )
            agents.append(contentsOf: response.agents)
            nextCursor = response.nextCursor
            syncToWidgets()
        } catch {
            // Silently fail for pagination
        }
        isLoadingMore = false
    }

    func startAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Constants.dashboardRefreshInterval))
                guard !Task.isCancelled else { break }
                await self?.silentRefresh()
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    func deleteAgent(_ agent: Agent) async -> Bool {
        do {
            try await apiClient.sendEmpty(.deleteAgent(id: agent.id))
            agents.removeAll { $0.id == agent.id }
            syncToWidgets()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Private

    private func silentRefresh() async {
        do {
            let response: AgentListResponse = try await apiClient.send(
                .listAgents(limit: 50)
            )
            agents = response.agents
            nextCursor = response.nextCursor
            syncToWidgets()
        } catch {
            // Silently fail for background refresh
        }
    }

    private func syncToWidgets() {
        appGroupStore.cacheAgents(agents)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
