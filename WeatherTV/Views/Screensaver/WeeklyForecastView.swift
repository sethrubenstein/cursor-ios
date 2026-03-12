import SwiftUI

/// Full-screen 7-day forecast view — first screensaver phase.
/// Mimics the iOS Weather app's main screen with current conditions + weekly overview.
struct WeeklyForecastView: View {
    let current: CurrentWeatherData
    let daily: [DayForecast]
    let unit: TemperatureUnit

    @State private var appeared = false

    var body: some View {
        ZStack {
            // Animated weather background
            AnimatedWeatherBackground(condition: current.condition)

            VStack(spacing: 0) {
                // MARK: - Top: Current Conditions
                VStack(spacing: 8) {
                    // Location
                    HStack(spacing: 8) {
                        Image(systemName: "location.fill")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.8))
                        Text(current.locationName)
                            .font(.system(size: 38, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 40)

                    // Current temperature + icon
                    HStack(alignment: .top, spacing: 24) {
                        HeroWeatherIconView(condition: current.condition, size: 90)

                        VStack(alignment: .leading, spacing: 4) {
                            LargeTemperatureView(temperature: current.temperature, unit: unit, fontSize: 110)
                            Text(current.condition.displayName)
                                .font(.system(size: 30, weight: .light, design: .rounded))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }

                    // Quick stats row
                    HStack(spacing: 40) {
                        QuickStatItem(icon: "thermometer", label: "Feels Like", value: current.feelsLike.tempString(unit: unit))
                        QuickStatItem(icon: "humidity", label: "Humidity", value: "\(Int(current.humidity * 100))%")
                        QuickStatItem(icon: "wind", label: "Wind", value: "\(Int(current.windSpeed)) km/h")
                        if current.uvIndex > 0 {
                            QuickStatItem(icon: "sun.max", label: "UV Index", value: "\(current.uvIndex)")
                        }
                    }
                    .padding(.horizontal, 60)
                    .padding(.vertical, 16)
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                    .padding(.horizontal, 100)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : -30)

                Spacer()

                // MARK: - Bottom: 7-Day Forecast Cards
                GlassCardView(cornerRadius: 24, padding: 24) {
                    VStack(spacing: 0) {
                        Text("7-DAY FORECAST")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 12)

                        HStack(spacing: 0) {
                            ForEach(Array(daily.prefix(7).enumerated()), id: \.element.id) { index, day in
                                DayRowView(forecast: day, unit: unit)

                                if index < min(daily.count, 7) - 1 {
                                    Divider()
                                        .background(.white.opacity(0.2))
                                        .frame(height: 80)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 60)
                .padding(.bottom, 40)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 30)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                appeared = true
            }
        }
        .onDisappear {
            appeared = false
        }
    }
}

// MARK: - Quick Stat Item

private struct QuickStatItem: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.7))
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.55))
        }
    }
}
