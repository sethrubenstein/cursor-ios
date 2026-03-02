import SwiftUI

struct AgentStatusBadge: View {
    let status: AgentStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.systemImage)
                .font(.caption2)
            Text(status.displayName)
                .font(.caption.bold())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .foregroundStyle(foregroundColor)
        .background(foregroundColor.opacity(0.15), in: Capsule())
    }

    private var foregroundColor: Color {
        switch status {
        case .creating: .orange
        case .running: .green
        case .finished: .blue
        case .failed: .red
        case .cancelled: .gray
        }
    }
}
