import Foundation
import CoreLocation

// MARK: - Weather Condition

/// Simplified weather condition enum mapped from WeatherKit's WKWeatherCondition
enum WeatherConditionType: String, CaseIterable {
    case clearDay
    case clearNight
    case partlyCloudy
    case cloudy
    case overcast
    case rain
    case heavyRain
    case drizzle
    case snow
    case flurries
    case thunderstorm
    case windy
    case foggy
    case haze
    case unknown

    var symbolName: String {
        switch self {
        case .clearDay:       return "sun.max.fill"
        case .clearNight:     return "moon.stars.fill"
        case .partlyCloudy:   return "cloud.sun.fill"
        case .cloudy:         return "cloud.fill"
        case .overcast:       return "smoke.fill"
        case .rain:           return "cloud.rain.fill"
        case .heavyRain:      return "cloud.heavyrain.fill"
        case .drizzle:        return "cloud.drizzle.fill"
        case .snow:           return "cloud.snow.fill"
        case .flurries:       return "wind.snow"
        case .thunderstorm:   return "cloud.bolt.rain.fill"
        case .windy:          return "wind"
        case .foggy:          return "cloud.fog.fill"
        case .haze:           return "sun.haze.fill"
        case .unknown:        return "questionmark.circle.fill"
        }
    }

    var displayName: String {
        switch self {
        case .clearDay:       return "Sunny"
        case .clearNight:     return "Clear"
        case .partlyCloudy:   return "Partly Cloudy"
        case .cloudy:         return "Cloudy"
        case .overcast:       return "Overcast"
        case .rain:           return "Rain"
        case .heavyRain:      return "Heavy Rain"
        case .drizzle:        return "Drizzle"
        case .snow:           return "Snow"
        case .flurries:       return "Flurries"
        case .thunderstorm:   return "Thunderstorm"
        case .windy:          return "Windy"
        case .foggy:          return "Foggy"
        case .haze:           return "Hazy"
        case .unknown:        return "Unknown"
        }
    }
}

// MARK: - Current Weather

struct CurrentWeatherData {
    let condition: WeatherConditionType
    let temperature: Double          // Celsius
    let feelsLike: Double            // Celsius
    let humidity: Double             // 0.0 - 1.0
    let windSpeed: Double            // km/h
    let uvIndex: Int
    let visibility: Double           // km
    let locationName: String
    let isDay: Bool

    static let placeholder = CurrentWeatherData(
        condition: .clearDay,
        temperature: 22,
        feelsLike: 21,
        humidity: 0.55,
        windSpeed: 12,
        uvIndex: 5,
        visibility: 16,
        locationName: "San Francisco",
        isDay: true
    )
}

// MARK: - Hourly Forecast

struct HourForecast: Identifiable {
    let id = UUID()
    let date: Date
    let condition: WeatherConditionType
    let temperature: Double      // Celsius
    let feelsLike: Double        // Celsius
    let humidity: Double         // 0.0 - 1.0
    let windSpeed: Double        // km/h
    let uvIndex: Int
    let precipProbability: Double // 0.0 - 1.0
    let isDay: Bool

    var hourString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        return formatter.string(from: date)
    }
}

// MARK: - Daily Forecast

struct DayForecast: Identifiable {
    let id = UUID()
    let date: Date
    let condition: WeatherConditionType
    let highTemp: Double         // Celsius
    let lowTemp: Double          // Celsius
    let precipProbability: Double // 0.0 - 1.0
    let hourly: [HourForecast]
    let uvIndex: Int
    let humidity: Double
    let windSpeed: Double

    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    var shortDayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    static let placeholders: [DayForecast] = {
        let base = Date()
        let conditions: [WeatherConditionType] = [.clearDay, .partlyCloudy, .rain, .cloudy, .clearDay, .thunderstorm, .clearDay]
        let highs: [Double] = [24, 21, 17, 19, 26, 15, 28]
        let lows: [Double]  = [14, 13, 11, 12, 16, 10, 17]
        return (0..<7).map { i in
            DayForecast(
                date: Calendar.current.date(byAdding: .day, value: i, to: base)!,
                condition: conditions[i],
                highTemp: highs[i],
                lowTemp: lows[i],
                precipProbability: conditions[i] == .rain ? 0.8 : 0.1,
                hourly: [],
                uvIndex: 5,
                humidity: 0.6,
                windSpeed: 12
            )
        }
    }()
}

// MARK: - Temperature Formatting

extension Double {
    /// Formatted temperature string in Celsius (default) or Fahrenheit
    func tempString(unit: TemperatureUnit = .celsius) -> String {
        switch unit {
        case .celsius:    return "\(Int(self.rounded()))°"
        case .fahrenheit: return "\(Int((self * 9/5 + 32).rounded()))°"
        }
    }
}

enum TemperatureUnit: String, CaseIterable {
    case celsius    = "°C"
    case fahrenheit = "°F"
}
