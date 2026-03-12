import Foundation
import CoreLocation
import Observation
#if canImport(WeatherKit)
import WeatherKit
#endif

// MARK: - WeatherService
// Uses WeatherKit when available (requires WeatherKit entitlement).
// Falls back to realistic placeholder data when WeatherKit is unavailable
// (e.g. simulator without entitlement, or during UI development).

@Observable
final class WeatherService {
    var current: CurrentWeatherData?
    var daily: [DayForecast] = []
    var hourlyToday: [HourForecast] = []
    var isLoading = false
    var error: Error?

    private var refreshTask: Task<Void, Never>?

    func startFetching(for location: CLLocation, locationName: String) {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.fetch(location: location, locationName: locationName)
                try? await Task.sleep(for: .seconds(600)) // refresh every 10 min
            }
        }
    }

    func stopFetching() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    // MARK: - Fetch

    @MainActor
    private func fetch(location: CLLocation, locationName: String) async {
        isLoading = true
        error = nil

        do {
            #if canImport(WeatherKit)
            if #available(tvOS 16.0, *) {
                try await fetchWithWeatherKit(location: location, locationName: locationName)
            } else {
                loadPlaceholderData(locationName: locationName)
            }
            #else
            loadPlaceholderData(locationName: locationName)
            #endif
        } catch {
            self.error = error
            loadPlaceholderData(locationName: locationName)
        }

        isLoading = false
    }

    // MARK: - WeatherKit Integration

    #if canImport(WeatherKit)
    @available(tvOS 16.0, *)
    private func fetchWithWeatherKit(location: CLLocation, locationName: String) async throws {
        let service = WeatherKit.WeatherService.shared
        let weather = try await service.weather(
            for: location,
            including: .current, .hourly, .daily
        )

        let isDay = weather.currentWeather.isDaylight
        let conditionType = mapWeatherKitCondition(weather.currentWeather.condition, isDay: isDay)

        current = CurrentWeatherData(
            condition: conditionType,
            temperature: weather.currentWeather.temperature.converted(to: .celsius).value,
            feelsLike: weather.currentWeather.apparentTemperature.converted(to: .celsius).value,
            humidity: weather.currentWeather.humidity,
            windSpeed: weather.currentWeather.wind.speed.converted(to: .kilometersPerHour).value,
            uvIndex: weather.currentWeather.uvIndex.value,
            visibility: weather.currentWeather.visibility.converted(to: .kilometers).value,
            locationName: locationName,
            isDay: isDay
        )

        hourlyToday = weather.hourlyForecast.forecast.prefix(24).map { hour in
            let hIsDay = hour.isDaylight
            return HourForecast(
                date: hour.date,
                condition: mapWeatherKitCondition(hour.condition, isDay: hIsDay),
                temperature: hour.temperature.converted(to: .celsius).value,
                feelsLike: hour.apparentTemperature.converted(to: .celsius).value,
                humidity: hour.humidity,
                windSpeed: hour.wind.speed.converted(to: .kilometersPerHour).value,
                uvIndex: hour.uvIndex.value,
                precipProbability: hour.precipitationChance,
                isDay: hIsDay
            )
        }

        daily = weather.dailyForecast.forecast.prefix(7).map { day in
            let dCondition = mapWeatherKitCondition(day.condition, isDay: true)
            return DayForecast(
                date: day.date,
                condition: dCondition,
                highTemp: day.highTemperature.converted(to: .celsius).value,
                lowTemp: day.lowTemperature.converted(to: .celsius).value,
                precipProbability: day.precipitationChance,
                hourly: [],
                uvIndex: day.uvIndex.value,
                humidity: 0.6,
                windSpeed: day.wind.speed.converted(to: .kilometersPerHour).value
            )
        }
    }

    @available(tvOS 16.0, *)
    private func mapWeatherKitCondition(_ condition: WeatherKit.WeatherCondition, isDay: Bool) -> WeatherConditionType {
        switch condition {
        case .clear:                                     return isDay ? .clearDay : .clearNight
        case .mostlyClear:                               return isDay ? .clearDay : .clearNight
        case .partlyCloudy:                              return .partlyCloudy
        case .mostlyCloudy:                              return .cloudy
        case .cloudy:                                    return .cloudy
        case .overcast:                                  return .overcast
        case .drizzle:                                   return .drizzle
        case .rain:                                      return .rain
        case .heavyRain:                                 return .heavyRain
        case .isolatedThunderstorms, .thunderstorms,
             .scatteredThunderstorms, .strongStorms:     return .thunderstorm
        case .snow, .heavySnow:                          return .snow
        case .flurries, .blowingSnow:                    return .flurries
        case .frigid:                                    return .snow
        case .hail, .mixedRainAndSleet:                  return .rain
        case .foggy:                                     return .foggy
        case .haze:                                      return .haze
        case .smoky:                                     return .haze
        case .blowingDust, .windy:                       return .windy
        case .hurricane, .tropicalStorm:                 return .thunderstorm
        case .breezy:                                    return .windy
        case .hot:                                       return isDay ? .clearDay : .clearNight
        default:                                         return .unknown
        }
    }
    #endif

    // MARK: - Placeholder Data (fallback when WeatherKit unavailable)

    private func loadPlaceholderData(locationName: String) {
        let base = Date()
        let hour = Calendar.current.component(.hour, from: base)
        let isDay = hour >= 6 && hour < 20

        current = CurrentWeatherData(
            condition: isDay ? .clearDay : .clearNight,
            temperature: 22,
            feelsLike: 21,
            humidity: 0.55,
            windSpeed: 14,
            uvIndex: isDay ? 5 : 0,
            visibility: 16,
            locationName: locationName,
            isDay: isDay
        )

        let conditions: [WeatherConditionType] = [.clearDay, .partlyCloudy, .rain, .cloudy, .clearDay, .thunderstorm, .clearDay]
        let highs: [Double]  = [24, 21, 17, 19, 26, 15, 28]
        let lows: [Double]   = [14, 13, 11, 12, 16, 10, 17]

        daily = (0..<7).map { i in
            DayForecast(
                date: Calendar.current.date(byAdding: .day, value: i, to: base)!,
                condition: conditions[i],
                highTemp: highs[i],
                lowTemp: lows[i],
                precipProbability: conditions[i] == .rain ? 0.8 : (conditions[i] == .thunderstorm ? 0.9 : 0.1),
                hourly: [],
                uvIndex: 5,
                humidity: 0.6,
                windSpeed: 12
            )
        }

        hourlyToday = (0..<24).map { i in
            let date = Calendar.current.date(byAdding: .hour, value: i, to: base)!
            let hourVal = Calendar.current.component(.hour, from: date)
            let dayHour = hourVal >= 6 && hourVal < 20
            let temp = 18.0 + 8 * sin(Double(hourVal - 6) * .pi / 14)
            return HourForecast(
                date: date,
                condition: dayHour ? .clearDay : .clearNight,
                temperature: temp,
                feelsLike: temp - 1,
                humidity: 0.5,
                windSpeed: 10,
                uvIndex: dayHour ? 4 : 0,
                precipProbability: 0.05,
                isDay: dayHour
            )
        }
    }
}
