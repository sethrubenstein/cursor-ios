import Foundation

struct RepositoryListResponse: Codable, Sendable {
    let repositories: [CursorRepository]
}

struct CursorRepository: Codable, Identifiable, Sendable, Hashable {
    var id: String { repository }
    let owner: String
    let name: String
    let repository: String

    var displayName: String { "\(owner)/\(name)" }
}
