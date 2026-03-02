import SwiftUI
import WidgetKit

struct AgentCountWidget: Widget {
    let kind = "AgentCountWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AgentCountProvider()) { entry in
            AgentCountWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Agent Status")
        .description("Shows the number of running Cursor Cloud Agents.")
        .supportedFamilies([.systemSmall])
    }
}

struct AgentCountWidgetView: View {
    let entry: AgentCountEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "cpu")
                    .foregroundStyle(.tint)
                Text("CursorHub")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(entry.runningCount)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(entry.runningCount > 0 ? .green : .secondary)

            Text(entry.runningCount == 1 ? "agent running" : "agents running")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("\(entry.totalCount) total")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .redacted(reason: entry.isPlaceholder ? .placeholder : [])
    }
}
