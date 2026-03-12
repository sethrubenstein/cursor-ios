import SwiftUI

/// Root view for the WeatherTV app.
/// Manages screensaver mode vs. interactive mode and drives location/weather fetching.
struct MainWeatherView: View {
    @Environment(AppState.self) private var appState
    @State private var isScreensaver = true
    @State private var inactivityTimer: Timer?
    private let inactivityTimeout: TimeInterval = 10

    private var current: CurrentWeatherData {
        appState.weatherService.current ?? .placeholder
    }

    private var daily: [DayForecast] {
        appState.weatherService.daily.isEmpty ? DayForecast.placeholders : appState.weatherService.daily
    }

    var body: some View {
        ZStack {
            if isScreensaver {
                ScreensaverView {
                    enterInteractiveMode()
                }
                .transition(.opacity)
                .ignoresSafeArea()
            } else {
                InteractiveModeView(onScreensaverRequest: {
                    enterScreensaverMode()
                })
                .transition(.opacity)
                .ignoresSafeArea()
                .onMoveCommand { _ in resetInactivityTimer() }
                .onPlayPauseCommand { resetInactivityTimer() }
                .onTapGesture { resetInactivityTimer() }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isScreensaver)
        .onChange(of: appState.locationService.location) { _, newLocation in
            if let loc = newLocation {
                appState.onLocationUpdate(loc)
            }
        }
        .onAppear {
            appState.locationService.requestLocation()
            startInactivityTimer()
        }
    }

    // MARK: - Mode Switching

    private func enterInteractiveMode() {
        isScreensaver = false
        startInactivityTimer()
    }

    private func enterScreensaverMode() {
        inactivityTimer?.invalidate()
        inactivityTimer = nil
        isScreensaver = true
    }

    private func startInactivityTimer() {
        inactivityTimer?.invalidate()
        inactivityTimer = Timer.scheduledTimer(withTimeInterval: inactivityTimeout, repeats: false) { _ in
            withAnimation { isScreensaver = true }
        }
    }

    private func resetInactivityTimer() {
        startInactivityTimer()
    }
}

// MARK: - Interactive Mode

/// Interactive browsing mode — tab-based with Siri Remote navigation.
struct InteractiveModeView: View {
    @Environment(AppState.self) private var appState
    var onScreensaverRequest: () -> Void

    @State private var selectedTab = 0

    private var current: CurrentWeatherData { appState.weatherService.current ?? .placeholder }
    private var daily: [DayForecast] { appState.weatherService.daily.isEmpty ? DayForecast.placeholders : appState.weatherService.daily }
    private var hourly: [HourForecast] { appState.weatherService.hourlyToday }

    var body: some View {
        TabView(selection: $selectedTab) {
            // Today
            DailyDetailView(
                current: current,
                hourly: hourly,
                today: daily.first,
                unit: appState.temperatureUnit
            )
            .tabItem { Label("Today", systemImage: "sun.max.fill") }
            .tag(0)

            // This Week
            WeeklyForecastView(
                current: current,
                daily: daily,
                unit: appState.temperatureUnit
            )
            .tabItem { Label("This Week", systemImage: "calendar") }
            .tag(1)

            // Settings
            SettingsView(onScreensaverRequest: onScreensaverRequest)
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(2)
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    var onScreensaverRequest: () -> Void

    var body: some View {
        ZStack {
            AnimatedWeatherBackground(condition: appState.weatherService.current?.condition ?? .clearDay)

            VStack(alignment: .leading, spacing: 30) {
                Text("Settings")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.bottom, 10)

                GlassCardView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Temperature")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))

                        HStack(spacing: 20) {
                            ForEach(TemperatureUnit.allCases, id: \.self) { unit in
                                Button(action: {
                                    appState.temperatureUnit = unit
                                }) {
                                    Text(unit.rawValue)
                                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                                        .foregroundStyle(appState.temperatureUnit == unit ? .black : .white)
                                        .frame(width: 80, height: 50)
                                        .background(appState.temperatureUnit == unit ? Color.white : Color.white.opacity(0.15))
                                        .cornerRadius(12)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                GlassCardView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Location")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))

                        HStack(spacing: 12) {
                            Image(systemName: "location.fill")
                                .foregroundStyle(.white)
                            Text(appState.locationService.locationName)
                                .font(.system(size: 22, weight: .medium, design: .rounded))
                                .foregroundStyle(.white)
                        }

                        Button("Refresh Location") {
                            appState.locationService.requestLocation()
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 18))
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(.top, 4)
                    }
                }

                Button(action: onScreensaverRequest) {
                    Label("Start Weather Channel", systemImage: "tv.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 16)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(14)
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(60)
        }
    }
}
