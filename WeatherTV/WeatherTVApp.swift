import SwiftUI

@main
struct WeatherTVApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            MainWeatherView()
                .environment(appState)
        }
    }
}
