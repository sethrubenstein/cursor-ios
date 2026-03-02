import Foundation

enum Constants {
    static let appGroupIdentifier = "group.com.cursorhub.shared"
    static let keychainServiceName = "com.cursorhub.keychain"
    static let apiBaseURL = URL(string: "https://api.cursor.com")!
    static let pollingInterval: TimeInterval = 10
    static let dashboardRefreshInterval: TimeInterval = 30
    static let widgetRefreshInterval: TimeInterval = 900  // 15 minutes
    static let widgetActiveRefreshInterval: TimeInterval = 300  // 5 minutes
    static let maxAgentListLimit = 100
    static let liveActivityDismissDelay: TimeInterval = 300  // 5 minutes
}
