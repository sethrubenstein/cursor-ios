import WidgetKit

struct AgentCountEntry: TimelineEntry {
    let date: Date
    let runningCount: Int
    let totalCount: Int
    let isPlaceholder: Bool

    static var placeholder: AgentCountEntry {
        AgentCountEntry(date: .now, runningCount: 2, totalCount: 8, isPlaceholder: true)
    }
}
