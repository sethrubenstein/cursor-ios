import SwiftUI

/// One row in the 7-day weekly forecast — mimics iOS Weather app's daily list.
struct DayRowView: View {
    let forecast: DayForecast
    let unit: TemperatureUnit
    var isExpanded: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            // Day name
            Text(forecast.isToday ? "Today" : forecast.shortDayName)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)

            // Weather icon
            WeatherIconView(condition: forecast.condition, size: 36, animated: false)

            // Precip probability if significant
            if forecast.precipProbability > 0.2 {
                Label("\(Int(forecast.precipProbability * 100))%", systemImage: "drop.fill")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: "6EC6FF"))
            }

            // High / Low
            HighLowTempView(high: forecast.highTemp, low: forecast.lowTemp, unit: unit, fontSize: 20)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background {
            if isExpanded {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.white.opacity(0.12))
            }
        }
    }
}
