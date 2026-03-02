import Foundation

struct APIKeyInfo: Codable, Sendable {
    let apiKeyName: String?
    let createdAt: String?
    let userEmail: String?
}
