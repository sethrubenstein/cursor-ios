import Foundation
import Observation

@Observable
final class AgentDetailViewModel {
    private let apiClient: CursorAPIClientProtocol
    let agentId: String

    var agent: Agent?
    var messages: [ConversationMessage] = []
    var isLoading = false
    var error: String?
    var followupText = ""
    var isSendingFollowup = false
    var isStoppingAgent = false

    private var refreshTask: Task<Void, Never>?

    init(apiClient: CursorAPIClientProtocol, agentId: String) {
        self.apiClient = apiClient
        self.agentId = agentId
    }

    func load() async {
        isLoading = true
        error = nil
        do {
            async let agentResult: Agent = apiClient.send(.getAgent(id: agentId))
            async let conversationResult: AgentConversation = apiClient.send(.getConversation(agentId: agentId))

            let (fetchedAgent, conversation) = try await (agentResult, conversationResult)
            agent = fetchedAgent
            messages = conversation.messages
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    func startAutoRefresh() {
        guard agent?.status.isActive == true else { return }
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Constants.pollingInterval))
                guard !Task.isCancelled else { break }
                await self?.silentRefresh()
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    func sendFollowup() async {
        let text = followupText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        isSendingFollowup = true
        do {
            let request = FollowupRequest(prompt: PromptContent(text: text))
            let _: FollowupResponse = try await apiClient.send(.followup(agentId: agentId, body: request))
            followupText = ""
            await silentRefresh()
        } catch {
            self.error = "Failed to send follow-up."
        }
        isSendingFollowup = false
    }

    func stopAgent() async {
        isStoppingAgent = true
        do {
            try await apiClient.sendEmpty(.stopAgent(id: agentId))
            await silentRefresh()
        } catch {
            self.error = "Failed to stop agent."
        }
        isStoppingAgent = false
    }

    // MARK: - Private

    private func silentRefresh() async {
        do {
            async let agentResult: Agent = apiClient.send(.getAgent(id: agentId))
            async let conversationResult: AgentConversation = apiClient.send(.getConversation(agentId: agentId))

            let (fetchedAgent, conversation) = try await (agentResult, conversationResult)
            agent = fetchedAgent
            messages = conversation.messages

            // Stop auto-refresh if agent is no longer active
            if !fetchedAgent.status.isActive {
                stopAutoRefresh()
            }
        } catch {
            // Silently fail for background refresh
        }
    }
}
