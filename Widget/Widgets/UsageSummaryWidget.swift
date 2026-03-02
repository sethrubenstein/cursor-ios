import SwiftUI
import WidgetKit

struct UsageSummaryWidget: Widget {
    let kind = "UsageSummaryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: UsageSummaryProvider()) { entry in
            UsageSummaryWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Usage Summary")
        .description("Overview of your Cursor Cloud Agent usage.")
        .supportedFamilies([.systemLarge])
    }
}

struct UsageSummaryWidgetView: View {
    let entry: UsageSummaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar")
                    .foregroundStyle(.tint)
                Text("CursorHub Usage")
                    .font(.headline)
                Spacer()
                Text(entry.date, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            // Big number
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.totalAgents)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                Text("total agents")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Status breakdown
            VStack(spacing: 8) {
                statusRow(label: "Running", count: entry.runningAgents, color: .green)
                statusRow(label: "Completed", count: entry.finishedAgents, color: .blue)
                statusRow(label: "Failed", count: entry.failedAgents, color: .red)
            }

            Spacer()

            // Bar chart representation
            GeometryReader { geometry in
                HStack(spacing: 2) {
                    if entry.totalAgents > 0 {
                        barSegment(
                            width: barWidth(entry.runningAgents, total: entry.totalAgents, in: geometry),
                            color: .green
                        )
                        barSegment(
                            width: barWidth(entry.finishedAgents, total: entry.totalAgents, in: geometry),
                            color: .blue
                        )
                        barSegment(
                            width: barWidth(entry.failedAgents, total: entry.totalAgents, in: geometry),
                            color: .red
                        )
                        let other = entry.totalAgents - entry.runningAgents - entry.finishedAgents - entry.failedAgents
                        if other > 0 {
                            barSegment(
                                width: barWidth(other, total: entry.totalAgents, in: geometry),
                                color: .gray.opacity(0.5)
                            )
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                    }
                }
            }
            .frame(height: 12)
        }
        .redacted(reason: entry.isPlaceholder ? .placeholder : [])
    }

    private func statusRow(label: String, count: Int, color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.subheadline)
            Spacer()
            Text("\(count)")
                .font(.subheadline.monospacedDigit().bold())
        }
    }

    private func barWidth(_ count: Int, total: Int, in geometry: GeometryProxy) -> CGFloat {
        guard total > 0 else { return 0 }
        return max(4, geometry.size.width * CGFloat(count) / CGFloat(total))
    }

    private func barSegment(width: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color)
            .frame(width: width)
    }
}
