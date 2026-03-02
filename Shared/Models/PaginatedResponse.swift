import Foundation

struct AgentListResponse: Codable, Sendable {
    let agents: [Agent]
    let nextCursor: String?
}

struct DeleteResponse: Codable, Sendable {
    let id: String
}

struct StopResponse: Codable, Sendable {
    let id: String
}

struct FollowupResponse: Codable, Sendable {
    let id: String
}
