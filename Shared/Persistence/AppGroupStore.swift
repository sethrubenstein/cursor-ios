import Foundation

/// Shared storage between the main app and widget extension via App Groups.
final class AppGroupStore: Sendable {
    static let shared = AppGroupStore()

    private let defaults: UserDefaults

    init(suiteName: String = Constants.appGroupIdentifier) {
        self.defaults = UserDefaults(suiteName: suiteName) ?? .standard
    }

    // MARK: - Agent Cache

    func cacheAgents(_ agents: [Agent]) {
        let data = try? JSONEncoder().encode(agents)
        defaults.set(data, forKey: "cached_agents")
        defaults.set(Date(), forKey: "cached_agents_date")
    }

    func cachedAgents() -> [Agent] {
        guard let data = defaults.data(forKey: "cached_agents") else { return [] }
        return (try? JSONDecoder().decode([Agent].self, from: data)) ?? []
    }

    func cachedAgentsDate() -> Date? {
        defaults.object(forKey: "cached_agents_date") as? Date
    }

    // MARK: - Usage Cache

    func cacheUsageSummary(_ summary: UsageSummarySnapshot) {
        let data = try? JSONEncoder().encode(summary)
        defaults.set(data, forKey: "cached_usage_summary")
    }

    func cachedUsageSummary() -> UsageSummarySnapshot? {
        guard let data = defaults.data(forKey: "cached_usage_summary") else { return nil }
        return try? JSONDecoder().decode(UsageSummarySnapshot.self, from: data)
    }

    // MARK: - Auth State Flag

    var hasAPIKey: Bool {
        get { defaults.bool(forKey: "has_api_key") }
        set { defaults.set(newValue, forKey: "has_api_key") }
    }
}
