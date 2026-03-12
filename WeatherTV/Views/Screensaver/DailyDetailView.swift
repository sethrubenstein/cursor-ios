import SwiftUI

/// Full-screen detailed daily view — second screensaver phase.
/// Shows today's hourly breakdown and key weather metrics.
struct DailyDetailView: View {
    let current: CurrentWeatherData
    let hourly: [HourForecast]
    let today: DayForecast?
    let unit: TemperatureUnit

    @State private var appeared = false
    @State private var selectedHourIndex: Int = 0

    private var displayHourly: [HourForecast] {
        Array(hourly.prefix(24))
    }

    var body: some View {
        ZStack {
            AnimatedWeatherBackground(condition: current.condition)

            VStack(spacing: 20) {
                // MARK: - Header
                HStack(alignment: .bottom, spacing: 30) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("TODAY")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                            .kerning(2)

                        Text(current.locationName)
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    HStack(alignment: .top, spacing: 16) {
                        HeroWeatherIconView(condition: current.condition, size: 70)
                        VStack(alignment: .leading, spacing: 2) {
                            LargeTemperatureView(temperature: current.temperature, unit: unit, fontSize: 80)
                            Text(current.condition.displayName)
                                .font(.system(size: 24, weight: .light, design: .rounded))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }

                    if let today {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("High / Low")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.55))
                            HighLowTempView(high: today.highTemp, low: today.lowTemp, unit: unit, fontSize: 26)
                        }
                    }
                }
                .padding(.horizontal, 60)
                .padding(.top, 30)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : -20)

                // MARK: - Hourly Forecast Scroll
                GlassCardView(cornerRadius: 24, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("HOURLY FORECAST", systemImage: "clock")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.horizontal, 8)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(Array(displayHourly.enumerated()), id: \.element.id) { index, hour in
                                    HourlyBarView(forecast: hour, unit: unit)
                                        .background {
                                            if index == selectedHourIndex {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(.white.opacity(0.12))
                                            }
                                        }
                                        .onTapGesture { selectedHourIndex = index }
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                }
                .padding(.horizontal, 60)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                // MARK: - Stats Grid
                LazyVGrid(
                    columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ],
                    spacing: 16
                ) {
                    TintedGlassCard(cornerRadius: 20, padding: 20) {
                        StatView(
                            label: "Feels Like",
                            value: current.feelsLike.tempString(unit: unit),
                            icon: "thermometer"
                        )
                    }

                    TintedGlassCard(cornerRadius: 20, padding: 20) {
                        StatView(
                            label: "Humidity",
                            value: "\(Int(current.humidity * 100))%",
                            icon: "humidity"
                        )
                    }

                    TintedGlassCard(cornerRadius: 20, padding: 20) {
                        StatView(
                            label: "Wind",
                            value: "\(Int(current.windSpeed)) km/h",
                            icon: "wind"
                        )
                    }

                    TintedGlassCard(cornerRadius: 20, padding: 20) {
                        StatView(
                            label: "UV Index",
                            value: uvDescription(current.uvIndex),
                            icon: "sun.max.fill"
                        )
                    }

                    TintedGlassCard(cornerRadius: 20, padding: 20) {
                        StatView(
                            label: "Visibility",
                            value: "\(Int(current.visibility)) km",
                            icon: "eye.fill"
                        )
                    }
                }
                .padding(.horizontal, 60)
                .padding(.bottom, 30)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.1)) {
                appeared = true
            }
        }
        .onDisappear {
            appeared = false
        }
    }

    private func uvDescription(_ index: Int) -> String {
        switch index {
        case 0...2: return "\(index) Low"
        case 3...5: return "\(index) Mod"
        case 6...7: return "\(index) High"
        case 8...10: return "\(index) V.High"
        default:    return "\(index) Ext"
        }
    }
}
