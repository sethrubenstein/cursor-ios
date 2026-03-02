import ActivityKit
import SwiftUI
import WidgetKit

struct AgentLiveActivity: Widget {
    let kind = "AgentLiveActivity"

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AgentActivityAttributes.self) { context in
            // MARK: - Lock Screen Presentation
            lockScreenView(context: context)
                .padding()
                .activityBackgroundTint(.black.opacity(0.8))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                // MARK: - Expanded Dynamic Island
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: statusIcon(for: context.state.status))
                        .foregroundStyle(statusColor(for: context.state.status))
                        .font(.title2)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.statusDisplayName)
                        .font(.headline)
                        .foregroundStyle(statusColor(for: context.state.status))
                }

                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.agentName)
                        .font(.headline)
                        .lineLimit(1)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "folder")
                                .font(.caption2)
                            Text(context.attributes.repositoryName)
                                .font(.caption)
                                .lineLimit(1)
                        }
                        .foregroundStyle(.secondary)

                        if let preview = context.state.lastMessagePreview {
                            Text(preview)
                                .font(.caption)
                                .lineLimit(2)
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Image(systemName: "clock")
                                .font(.caption2)
                            Text(context.state.startedAt, style: .relative)
                                .font(.caption2)
                            Spacer()
                            Text("Updated ")
                                .font(.caption2) +
                            Text(context.state.updatedAt, style: .relative)
                                .font(.caption2) +
                            Text(" ago")
                                .font(.caption2)
                        }
                        .foregroundStyle(.tertiary)
                    }
                }

            } compactLeading: {
                // MARK: - Compact Leading
                Image(systemName: statusIcon(for: context.state.status))
                    .foregroundStyle(statusColor(for: context.state.status))

            } compactTrailing: {
                // MARK: - Compact Trailing
                Text(context.state.statusDisplayName)
                    .font(.caption2)
                    .foregroundStyle(statusColor(for: context.state.status))

            } minimal: {
                // MARK: - Minimal
                Image(systemName: statusIcon(for: context.state.status))
                    .foregroundStyle(statusColor(for: context.state.status))
            }
        }
    }

    // MARK: - Lock Screen View

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<AgentActivityAttributes>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "cpu")
                    .foregroundStyle(.tint)
                Text(context.attributes.agentName)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(context.state.statusDisplayName)
                    .font(.subheadline.bold())
                    .foregroundStyle(statusColor(for: context.state.status))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        statusColor(for: context.state.status).opacity(0.2),
                        in: Capsule()
                    )
            }

            // Repository
            HStack(spacing: 4) {
                Image(systemName: "folder")
                    .font(.caption)
                Text(context.attributes.repositoryName)
                    .font(.caption)
            }
            .foregroundStyle(.secondary)

            // Last message
            if let preview = context.state.lastMessagePreview {
                Text(preview)
                    .font(.caption)
                    .lineLimit(2)
                    .foregroundStyle(.secondary)
            }

            // Footer with timing
            HStack {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(context.state.startedAt, style: .relative)
                    .font(.caption2)
                Spacer()
                if context.state.status == AgentStatus.running.rawValue {
                    ProgressView()
                        .scaleEffect(0.6)
                }
            }
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Helpers

    private func statusIcon(for status: String) -> String {
        switch status {
        case "CREATING": "gear"
        case "RUNNING": "play.circle.fill"
        case "FINISHED": "checkmark.circle.fill"
        case "FAILED": "exclamationmark.triangle.fill"
        case "CANCELLED": "stop.circle.fill"
        default: "questionmark.circle"
        }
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
