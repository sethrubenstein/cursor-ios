import SwiftUI

/// Large prominent temperature display like the iOS Weather app's main temperature.
struct LargeTemperatureView: View {
    let temperature: Double
    let unit: TemperatureUnit
    var fontSize: CGFloat = 120

    var body: some View {
        Text(temperature.tempString(unit: unit))
            .font(.system(size: fontSize, weight: .thin, design: .rounded))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}

/// Compact temperature label for forecast rows
struct CompactTempView: View {
    let temperature: Double
    let unit: TemperatureUnit
    var fontSize: CGFloat = 28
    var weight: Font.Weight = .medium

    var body: some View {
        Text(temperature.tempString(unit: unit))
            .font(.system(size: fontSize, weight: weight, design: .rounded))
            .foregroundStyle(.white)
    }
}

/// High/Low temperature pair
struct HighLowTempView: View {
    let high: Double
    let low: Double
    let unit: TemperatureUnit
    var fontSize: CGFloat = 22

    var body: some View {
        HStack(spacing: 6) {
            Text(high.tempString(unit: unit))
                .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text(low.tempString(unit: unit))
                .font(.system(size: fontSize, weight: .regular, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}

/// Stat card: label + value
struct StatView: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(label, systemImage: icon)
                .font(.caption)
                .textCase(.uppercase)
                .foregroundStyle(.white.opacity(0.55))
                .labelStyle(.iconOnly)

            HStack(spacing: 4) {
                Image(systemName: icon)
                    .foregroundStyle(.white.opacity(0.7))
                    .font(.caption)
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .textCase(.uppercase)
            }

            Text(value)
                .font(.system(size: 26, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
        }
    }
}
