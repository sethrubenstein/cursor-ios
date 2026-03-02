import WidgetKit

struct UsageSummaryEntry: TimelineEntry {
    let date: Date
    let totalAgents: Int
    let runningAgents: Int
    let finishedAgents: Int
    let failedAgents: Int
    let isPlaceholder: Bool

    static var placeholder: UsageSummaryEntry {
        UsageSummaryEntry(
            date: .now,
            totalAgents: 24,
            runningAgents: 3,
            finishedAgents: 18,
            failedAgents: 3,
            isPlaceholder: true
        )
    }
}
