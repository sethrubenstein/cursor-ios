import Foundation
import Observation

@Observable
final class SettingsViewModel {
    private let apiClient: CursorAPIClientProtocol
    private let keychainService: KeychainServiceProtocol

    var userInfo: APIKeyInfo?
    var isLoading = false
    var maskedAPIKey: String

    init(apiClient: CursorAPIClientProtocol, keychainService: KeychainServiceProtocol) {
        self.apiClient = apiClient
        self.keychainService = keychainService

        if let key = keychainService.retrieveAPIKey() {
            let prefix = String(key.prefix(8))
            let suffix = String(key.suffix(4))
            self.maskedAPIKey = "\(prefix)...\(suffix)"
        } else {
            self.maskedAPIKey = "Not set"
        }
    }

    func loadUserInfo() async {
        isLoading = true
        do {
            userInfo = try await apiClient.send(.me)
        } catch {
            // Non-critical, show what we have
        }
        isLoading = false
    }
}
