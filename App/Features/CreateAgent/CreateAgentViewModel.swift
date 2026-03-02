import Foundation
import Observation

@Observable
final class CreateAgentViewModel {
    private let apiClient: CursorAPIClientProtocol

    var repositories: [CursorRepository] = []
    var models: [String] = []
    var selectedRepository: CursorRepository?
    var selectedModel: String?
    var promptText = ""
    var branchName = ""
    var autoCreatePR = true

    var isLoadingRepos = false
    var isLoadingModels = false
    var isCreating = false
    var error: String?
    var createdAgent: Agent?

    var canCreate: Bool {
        selectedRepository != nil && !promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(apiClient: CursorAPIClientProtocol) {
        self.apiClient = apiClient
    }

    func loadInitialData() async {
        async let repoTask: () = loadRepositories()
        async let modelTask: () = loadModels()
        _ = await (repoTask, modelTask)
    }

    func createAgent() async {
        guard let repo = selectedRepository else { return }
        let prompt = promptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty else { return }

        isCreating = true
        error = nil

        do {
            let request = CreateAgentRequest(
                prompt: PromptContent(text: prompt),
                source: AgentSource(
                    repository: repo.repository,
                    ref: nil
                ),
                model: selectedModel,
                target: CreateAgentTarget(
                    branchName: branchName.isEmpty ? nil : branchName,
                    autoCreatePr: autoCreatePR
                )
            )
            let agent: Agent = try await apiClient.send(.createAgent(body: request))
            createdAgent = agent
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        isCreating = false
    }

    // MARK: - Private

    private func loadRepositories() async {
        isLoadingRepos = true
        do {
            let response: RepositoryListResponse = try await apiClient.send(.repositories)
            repositories = response.repositories
        } catch {
            // Repos are rate-limited; show empty state gracefully
        }
        isLoadingRepos = false
    }

    private func loadModels() async {
        isLoadingModels = true
        do {
            let response: ModelListResponse = try await apiClient.send(.models)
            models = response.models
        } catch {
            // Use empty list, user can still proceed without model selection
        }
        isLoadingModels = false
    }
}
