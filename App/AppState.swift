import Foundation
import Observation

@Observable
final class AppState {
    let keychainService: KeychainServiceProtocol
    let apiClient: CursorAPIClientProtocol
    let appGroupStore: AppGroupStore
    let liveActivityManager: LiveActivityManager
    let pollingService: AgentPollingService

    var isAuthenticated: Bool
    var currentUser: APIKeyInfo?

    init() {
        let keychain = KeychainService()
        let apiClient = CursorAPIClient(keychainService: keychain)
        let lam = LiveActivityManager()

        self.keychainService = keychain
        self.apiClient = apiClient
        self.appGroupStore = AppGroupStore.shared
        self.liveActivityManager = lam
        self.pollingService = AgentPollingService(apiClient: apiClient, liveActivityManager: lam)
        self.isAuthenticated = keychain.retrieveAPIKey() != nil
    }

    func login(apiKey: String) async throws {
        // Temporarily store the key so the API client can use it
        guard keychainService.storeAPIKey(apiKey) else {
            throw APIError.networkError(NSError(domain: "Keychain", code: -1))
        }

        do {
            let info: APIKeyInfo = try await apiClient.send(.me)
            currentUser = info
            appGroupStore.hasAPIKey = true
            isAuthenticated = true
        } catch {
            // Remove the key if validation fails
            keychainService.deleteAPIKey()
            appGroupStore.hasAPIKey = false
            throw error
        }
    }

    func logout() {
        keychainService.deleteAPIKey()
        appGroupStore.hasAPIKey = false
        currentUser = nil
        isAuthenticated = false
    }
}
