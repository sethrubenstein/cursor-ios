import Foundation

/// Status values returned by the Cursor Cloud Agent API.
enum AgentStatus: String, Codable, CaseIterable, Sendable {
    case creating = "CREATING"
    case running = "RUNNING"
    case finished = "FINISHED"
    case failed = "FAILED"
    case cancelled = "CANCELLED"

    var displayName: String {
        switch self {
        case .creating: "Creating"
        case .running: "Running"
        case .finished: "Finished"
        case .failed: "Failed"
        case .cancelled: "Cancelled"
        }
    }

    var isActive: Bool {
        self == .creating || self == .running
    }

    var systemImage: String {
        switch self {
        case .creating: "gear"
        case .running: "play.circle.fill"
        case .finished: "checkmark.circle.fill"
        case .failed: "exclamationmark.triangle.fill"
        case .cancelled: "stop.circle.fill"
        }
    }
}

struct Agent: Codable, Identifiable, Sendable, Hashable {
    let id: String
    let name: String
    let status: AgentStatus
    let source: AgentSource?
    let target: AgentTarget?
    let summary: String?
    let createdAt: String

    var createdDate: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: createdAt) ?? ISO8601DateFormatter().date(from: createdAt)
    }

    var repositoryName: String {
        guard let repo = source?.repository else { return "Unknown" }
        // Extract "owner/name" from full GitHub URL
        let components = repo.replacingOccurrences(of: ".git", with: "").split(separator: "/")
        if components.count >= 2 {
            return "\(components[components.count - 2])/\(components[components.count - 1])"
        }
        return repo
    }
}

struct AgentSource: Codable, Sendable, Hashable {
    let repository: String
    let ref: String?
}

struct AgentTarget: Codable, Sendable, Hashable {
    let branchName: String?
    let url: String?
    let autoCreatePr: Bool?
    let openAsCursorGithubApp: Bool?
    let skipReviewerRequest: Bool?
}
