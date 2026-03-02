import SwiftUI

struct AgentRowView: View {
    let agent: Agent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(agent.name)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                AgentStatusBadge(status: agent.status)
            }

            HStack(spacing: 12) {
                Label(agent.repositoryName, systemImage: "folder")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if let branch = agent.target?.branchName {
                    Label(branch, systemImage: "arrow.triangle.branch")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            if let date = agent.createdDate {
                Text(date, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
