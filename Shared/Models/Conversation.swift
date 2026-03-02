import Foundation

struct AgentConversation: Codable, Sendable {
    let messages: [ConversationMessage]
}

struct ConversationMessage: Codable, Identifiable, Sendable {
    let id: String
    let type: MessageType
    let text: String

    enum MessageType: String, Codable, Sendable {
        case userMessage = "user_message"
        case assistantMessage = "assistant_message"

        var isUser: Bool { self == .userMessage }
    }

    enum CodingKeys: String, CodingKey {
        case id, type, text
    }

    init(id: String = UUID().uuidString, type: MessageType, text: String) {
        self.id = id
        self.type = type
        self.text = text
    }
}
