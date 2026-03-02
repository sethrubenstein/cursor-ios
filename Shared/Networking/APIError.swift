import Foundation

enum APIError: Error, LocalizedError {
    case notAuthenticated
    case rateLimited
    case forbidden
    case notFound
    case invalidResponse
    case httpError(statusCode: Int, data: Data)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            "Not authenticated. Please check your API key."
        case .rateLimited:
            "Rate limited. Please wait before trying again."
        case .forbidden:
            "Access denied. Your API key may not have sufficient permissions."
        case .notFound:
            "Resource not found."
        case .invalidResponse:
            "Invalid response from server."
        case .httpError(let code, _):
            "Server error (HTTP \(code))."
        case .decodingError(let error):
            "Failed to parse response: \(error.localizedDescription)"
        case .networkError(let error):
            "Network error: \(error.localizedDescription)"
        }
    }
}
