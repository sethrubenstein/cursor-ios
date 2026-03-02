import SwiftUI

struct ConversationBubbleView: View {
    let message: ConversationMessage

    var body: some View {
        HStack {
            if message.type.isUser { Spacer(minLength: 40) }

            VStack(alignment: message.type.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.type.isUser ? "You" : "Agent")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)

                Text(message.text)
                    .font(.subheadline)
                    .padding(12)
                    .background(
                        message.type.isUser
                            ? Color.accentColor.opacity(0.15)
                            : Color(.systemGray5),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                    .textSelection(.enabled)
            }

            if !message.type.isUser { Spacer(minLength: 40) }
        }
    }
}
