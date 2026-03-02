import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}

enum CursorEndpoint {
    case me
    case models
    case repositories
    case listAgents(limit: Int = 20, cursor: String? = nil, status: String? = nil)
    case getAgent(id: String)
    case getConversation(agentId: String)
    case createAgent(body: CreateAgentRequest)
    case followup(agentId: String, body: FollowupRequest)
    case stopAgent(id: String)
    case deleteAgent(id: String)

    var path: String {
        switch self {
        case .me: "/v0/me"
        case .models: "/v0/models"
        case .repositories: "/v0/repositories"
        case .listAgents: "/v0/agents"
        case .getAgent(let id): "/v0/agents/\(id)"
        case .getConversation(let agentId): "/v0/agents/\(agentId)/conversation"
        case .createAgent: "/v0/agents"
        case .followup(let agentId, _): "/v0/agents/\(agentId)/followup"
        case .stopAgent(let id): "/v0/agents/\(id)/stop"
        case .deleteAgent(let id): "/v0/agents/\(id)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .me, .models, .repositories, .listAgents, .getAgent, .getConversation:
            .get
        case .createAgent, .followup, .stopAgent:
            .post
        case .deleteAgent:
            .delete
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .listAgents(let limit, let cursor, let status):
            var items = [URLQueryItem(name: "limit", value: "\(limit)")]
            if let cursor { items.append(URLQueryItem(name: "cursor", value: cursor)) }
            if let status { items.append(URLQueryItem(name: "status", value: status)) }
            return items
        default:
            return nil
        }
    }

    var body: (any Encodable)? {
        switch self {
        case .createAgent(let body): body
        case .followup(_, let body): body
        default: nil
        }
    }
}

// MARK: - Request Bodies

struct CreateAgentRequest: Codable, Sendable {
    let prompt: PromptContent
    let source: AgentSource
    let model: String?
    let target: CreateAgentTarget?
}

struct PromptContent: Codable, Sendable {
    let text: String
    let images: [String]?

    init(text: String, images: [String]? = nil) {
        self.text = text
        self.images = images
    }
}

struct CreateAgentTarget: Codable, Sendable {
    let branchName: String?
    let autoCreatePr: Bool?
}

struct FollowupRequest: Codable, Sendable {
    let prompt: PromptContent
}
