import Foundation

actor AgentPollingService {
    private let apiClient: CursorAPIClientProtocol
    private let liveActivityManager: LiveActivityManager
    private var pollingTask: Task<Void, Never>?
    private var trackedAgentIds: Set<String> = []

    init(apiClient: CursorAPIClientProtocol, liveActivityManager: LiveActivityManager) {
        self.apiClient = apiClient
        self.liveActivityManager = liveActivityManager
    }

    func startPolling(agentId: String) {
        trackedAgentIds.insert(agentId)
        ensurePollingRunning()
    }

    func stopPolling(agentId: String) {
        trackedAgentIds.remove(agentId)
        if trackedAgentIds.isEmpty {
            pollingTask?.cancel()
            pollingTask = nil
        }
    }

    func stopAll() {
        trackedAgentIds.removeAll()
        pollingTask?.cancel()
        pollingTask = nil
    }

    // MARK: - Private

    private func ensurePollingRunning() {
        guard pollingTask == nil else { return }
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.pollAllTracked()
                try? await Task.sleep(for: .seconds(Constants.pollingInterval))
            }
        }
    }

    private func pollAllTracked() async {
        for agentId in trackedAgentIds {
            await pollAgent(agentId)
        }

        if trackedAgentIds.isEmpty {
            pollingTask?.cancel()
            pollingTask = nil
        }
    }

    private func pollAgent(_ agentId: String) async {
        do {
            let agent: Agent = try await apiClient.send(.getAgent(id: agentId))

            // Get last message preview for the Live Activity
            var lastMessage: String?
            if let conversation: AgentConversation = try? await apiClient.send(
                .getConversation(agentId: agentId)
            ) {
                lastMessage = conversation.messages.last?.text
                // Truncate for Live Activity 4KB limit
                if let msg = lastMessage, msg.count > 200 {
                    lastMessage = String(msg.prefix(200)) + "..."
                }
            }

            await liveActivityManager.update(
                agentId: agentId,
                status: agent.status,
                lastMessage: lastMessage
            )

            // If agent is no longer active, end the Live Activity
            if !agent.status.isActive {
                await liveActivityManager.stopTracking(
                    agentId: agentId,
                    finalStatus: agent.status
                )
                trackedAgentIds.remove(agentId)
            }
        } catch {
            // Continue polling other agents even if one fails
        }
    }
}
