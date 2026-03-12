import Foundation

enum ScreensaverPhase: CaseIterable {
    case weeklyForecast
    case dailyDetail
    case youtube

    var duration: TimeInterval {
        switch self {
        case .weeklyForecast: return 30
        case .dailyDetail:    return 30
        case .youtube:        return 120
        }
    }

    var next: ScreensaverPhase {
        let all = ScreensaverPhase.allCases
        let idx = all.firstIndex(of: self)!
        return all[(idx + 1) % all.count]
    }

    var title: String {
        switch self {
        case .weeklyForecast: return "7-Day Forecast"
        case .dailyDetail:    return "Today's Detail"
        case .youtube:        return "Weather Nation"
        }
    }
}
