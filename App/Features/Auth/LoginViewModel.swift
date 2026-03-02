import Foundation
import Observation

@Observable
final class LoginViewModel {
    var apiKey: String = ""
    var isLoading = false
    var error: String?

    func login(appState: AppState) async {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else { return }

        isLoading = true
        error = nil

        do {
            try await appState.login(apiKey: trimmedKey)
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }
}
