import SpriteKit

/// Returns the appropriate animated SKScene for a given weather condition.
enum WeatherSceneFactory {
    static func scene(for condition: WeatherConditionType) -> SKScene {
        let size = CGSize(width: 1920, height: 1080) // Full HD for tvOS
        switch condition {
        case .clearDay:       return SunnyDayScene(size: size)
        case .clearNight:     return ClearNightScene(size: size)
        case .partlyCloudy:   return PartlyCloudyScene(size: size)
        case .cloudy,
             .overcast:       return CloudyScene(size: size)
        case .rain,
             .drizzle:        return RainScene(size: size)
        case .heavyRain:      return HeavyRainScene(size: size)
        case .snow,
             .flurries:       return SnowScene(size: size)
        case .thunderstorm:   return ThunderstormScene(size: size)
        case .windy,
             .haze,
             .foggy:          return WindyHazeScene(size: size)
        case .unknown:        return CloudyScene(size: size)
        }
    }
}
