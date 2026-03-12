import SwiftUI

/// Single vertical column showing one hour's forecast — mimics iOS Weather app's hourly scroll.
struct HourlyBarView: View {
    let forecast: HourForecast
    let unit: TemperatureUnit

    var body: some View {
        VStack(spacing: 10) {
            Text(forecast.hourString)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))

            WeatherIconView(condition: forecast.condition, size: 30, animated: false)

            CompactTempView(temperature: forecast.temperature, unit: unit, fontSize: 22)

            // Precip probability
            if forecast.precipProbability > 0.15 {
                Text("\(Int(forecast.precipProbability * 100))%")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color(hex: "6EC6FF"))
            } else {
                // Invisible spacer to keep alignment consistent
                Text(" ")
                    .font(.system(size: 14))
            }
        }
        .frame(width: 80)
        .padding(.vertical, 12)
    }
}
