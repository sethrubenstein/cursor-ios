import ActivityKit
import Foundation

struct AgentActivityAttributes: ActivityAttributes {
    /// Static data — set once when the Live Activity starts.
    let agentId: String
    let agentName: String
    let repositoryName: String

    /// Dynamic data — updated as the agent progresses.
    struct ContentState: Codable, Hashable {
        let status: String
        let statusDisplayName: String
        let lastMessagePreview: String?
        let startedAt: Date
        let updatedAt: Date
    }
}
