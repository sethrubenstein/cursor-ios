import ActivityKit
import Foundation
import Observation

@Observable
final class LiveActivityManager {
    private var activities: [String: Activity<AgentActivityAttributes>] = [:]

    var trackedAgentIds: Set<String> {
        Set(activities.keys)
    }

    func isTracking(_ agentId: String) -> Bool {
        activities[agentId] != nil
    }

    func startTracking(agent: Agent) throws {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            throw LiveActivityError.notAuthorized
        }
        guard agent.status.isActive else {
            throw LiveActivityError.agentNotActive
        }
        // Don't start duplicate activities
        guard activities[agent.id] == nil else { return }

        let attributes = AgentActivityAttributes(
            agentId: agent.id,
            agentName: agent.name,
            repositoryName: agent.repositoryName
        )

        let initialState = AgentActivityAttributes.ContentState(
            status: agent.status.rawValue,
            statusDisplayName: agent.status.displayName,
            lastMessagePreview: nil,
            startedAt: agent.createdDate ?? Date(),
            updatedAt: Date()
        )

        let content = ActivityContent(state: initialState, staleDate: nil)
        let activity = try Activity.request(
            attributes: attributes,
            content: content,
            pushType: nil
        )

        activities[agent.id] = activity
    }

    func update(agentId: String, status: AgentStatus, lastMessage: String?) async {
        guard let activity = activities[agentId] else { return }

        let updatedState = AgentActivityAttributes.ContentState(
            status: status.rawValue,
            statusDisplayName: status.displayName,
            lastMessagePreview: lastMessage,
            startedAt: activity.content.state.startedAt,
            updatedAt: Date()
        )

        let content = ActivityContent(state: updatedState, staleDate: nil)
        await activity.update(content)
    }

    func stopTracking(agentId: String, finalStatus: AgentStatus) async {
        guard let activity = activities[agentId] else { return }

        let finalState = AgentActivityAttributes.ContentState(
            status: finalStatus.rawValue,
            statusDisplayName: finalStatus.displayName,
            lastMessagePreview: nil,
            startedAt: activity.content.state.startedAt,
            updatedAt: Date()
        )

        let content = ActivityContent(state: finalState, staleDate: nil)
        await activity.end(
            content,
            dismissalPolicy: .after(.now.addingTimeInterval(Constants.liveActivityDismissDelay))
        )

        activities.removeValue(forKey: agentId)
    }
}

enum LiveActivityError: Error, LocalizedError {
    case notAuthorized
    case agentNotActive

    var errorDescription: String? {
        switch self {
        case .notAuthorized: "Live Activities are not enabled. Enable them in Settings → CursorHub."
        case .agentNotActive: "Only active agents can be monitored with Live Activities."
        }
    }
}
