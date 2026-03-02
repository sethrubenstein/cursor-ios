import WidgetKit

struct RecentAgentsEntry: TimelineEntry {
    let date: Date
    let agents: [AgentSnapshot]
    let isPlaceholder: Bool

    static var placeholder: RecentAgentsEntry {
        RecentAgentsEntry(
            date: .now,
            agents: [
                AgentSnapshot(name: "Fix auth bug", status: "RUNNING", repoName: "my-app"),
                AgentSnapshot(name: "Add tests", status: "FINISHED", repoName: "my-app"),
                AgentSnapshot(name: "Refactor API", status: "CREATING", repoName: "backend"),
            ],
            isPlaceholder: true
        )
    }
}

struct AgentSnapshot: Codable, Identifiable {
    var id: String { name + status }
    let name: String
    let status: String
    let repoName: String
}
