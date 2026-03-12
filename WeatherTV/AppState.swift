import Foundation
import Observation
import CoreLocation

@Observable
final class AppState {
    let weatherService = WeatherService()
    let locationService = LocationService()
    let musicService = MusicService()

    var temperatureUnit: TemperatureUnit = .celsius
    var isScreensaverActive = true

    init() {
        locationService.requestLocation()
    }

    /// Called whenever location updates — triggers weather refresh
    func onLocationUpdate(_ location: CLLocation) {
        weatherService.startFetching(
            for: location,
            locationName: locationService.locationName
        )
    }
}
