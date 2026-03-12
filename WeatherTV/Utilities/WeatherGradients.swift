import SwiftUI

struct WeatherGradient {
    let topColor: Color
    let bottomColor: Color

    var linearGradient: LinearGradient {
        LinearGradient(
            colors: [topColor, bottomColor],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

extension WeatherConditionType {
    var gradient: WeatherGradient {
        switch self {
        case .clearDay:
            return WeatherGradient(
                topColor: Color(hex: "1C90C0"),
                bottomColor: Color(hex: "0F5F8A")
            )
        case .clearNight:
            return WeatherGradient(
                topColor: Color(hex: "0F1F3D"),
                bottomColor: Color(hex: "1A2744")
            )
        case .partlyCloudy:
            return WeatherGradient(
                topColor: Color(hex: "4A90C4"),
                bottomColor: Color(hex: "2E6A9A")
            )
        case .cloudy, .overcast:
            return WeatherGradient(
                topColor: Color(hex: "57606E"),
                bottomColor: Color(hex: "3D4148")
            )
        case .rain, .drizzle:
            return WeatherGradient(
                topColor: Color(hex: "4C5969"),
                bottomColor: Color(hex: "2E3A44")
            )
        case .heavyRain:
            return WeatherGradient(
                topColor: Color(hex: "2C3B4A"),
                bottomColor: Color(hex: "1A2530")
            )
        case .snow, .flurries:
            return WeatherGradient(
                topColor: Color(hex: "9DB1C7"),
                bottomColor: Color(hex: "7B93AB")
            )
        case .thunderstorm:
            return WeatherGradient(
                topColor: Color(hex: "2D2D3A"),
                bottomColor: Color(hex: "1A1A24")
            )
        case .windy, .haze:
            return WeatherGradient(
                topColor: Color(hex: "8B9BA8"),
                bottomColor: Color(hex: "6B7D8A")
            )
        case .foggy:
            return WeatherGradient(
                topColor: Color(hex: "A0A8B0"),
                bottomColor: Color(hex: "7A8490")
            )
        case .unknown:
            return WeatherGradient(
                topColor: Color(hex: "4A5568"),
                bottomColor: Color(hex: "2D3748")
            )
        }
    }

    /// Base sky color used as SpriteKit scene background
    var skyColor: Color {
        gradient.topColor
    }
}

// MARK: - Color Hex Init

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
