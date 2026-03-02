import Foundation

struct UsageSummarySnapshot: Codable, Sendable {
    let totalAgents: Int
    let runningAgents: Int
    let finishedAgents: Int
    let failedAgents: Int
    let modelBreakdown: [String: Int]
    let snapshotDate: Date
}
