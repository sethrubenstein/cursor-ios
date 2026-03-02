import SwiftUI
import WidgetKit

struct RecentAgentsWidget: Widget {
    let kind = "RecentAgentsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RecentAgentsProvider()) { entry in
            RecentAgentsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Recent Agents")
        .description("Shows your most recent Cursor Cloud Agents.")
        .supportedFamilies([.systemMedium])
    }
}

struct RecentAgentsWidgetView: View {
    let entry: RecentAgentsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "cpu")
                    .foregroundStyle(.tint)
                Text("CursorHub")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Text(entry.date, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if entry.agents.isEmpty {
                Spacer()
                Text("No agents yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ForEach(entry.agents) { agent in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(statusColor(for: agent.status))
                            .frame(width: 8, height: 8)
                        Text(agent.name)
                            .font(.subheadline)
                            .lineLimit(1)
                        Spacer()
                        Text(agent.repoName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .redacted(reason: entry.isPlaceholder ? .placeholder : [])
    }

    private func statusColor(for status: String) -> Color {
        switch status {
        case "CREATING": .orange
        case "RUNNING": .green
        case "FINISHED": .blue
        case "FAILED": .red
        case "CANCELLED": .gray
        default: .secondary
        }
    }
}
