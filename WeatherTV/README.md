# WeatherTV — Apple TV Weather App

A tvOS app that mimics the look and feel of Apple's iOS Weather app with a "Weather Channel" screensaver mode.

## Features

- **Animated weather backgrounds** using SpriteKit particle systems (rain, snow, sun rays, stars, lightning, fog)
- **Weather Channel screensaver** that auto-rotates every 30–120 seconds:
  1. 7-day weekly forecast (30s)
  2. Detailed hourly forecast + stats (30s)
  3. Weather Nation YouTube channel (120s)
- **Streaming ambient music** via AVPlayer (SomaFM Drone Zone by default)
- **WeatherKit integration** for real-time weather data
- **Location-aware** with CoreLocation + reverse geocoding
- **iOS Weather app UI**: dark gradients, frosted glass cards, SF Symbol icons
- **Siri Remote support**: press any button to exit screensaver

## Xcode Setup

### 1. Add tvOS Target

1. In Xcode, `File → New → Target → tvOS → App`
2. Product Name: `WeatherTV`
3. Bundle ID: `com.weathertv.app`
4. Deployment Target: tvOS 17.0+
5. Interface: SwiftUI

### 2. Add Source Files

Add all files from the `WeatherTV/` folder to the new target:
- Models, Services, Views, Backgrounds, Utilities

### 3. Enable Capabilities

Under Signing & Capabilities:
- ✅ **WeatherKit** — for real-time weather data
- ✅ **Background Modes → Audio** — keeps music playing during screensaver

### 4. Info.plist Keys

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Used to show local weather conditions</string>
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

### 5. Framework Linkages

All Apple frameworks — no external dependencies:
- `WeatherKit.framework`
- `CoreLocation.framework`
- `AVFoundation.framework`
- `WebKit.framework`
- `SpriteKit.framework`

## Architecture

```
WeatherTV/
├── WeatherTVApp.swift          # @main entry point
├── AppState.swift              # @Observable global state
├── Models/
│   ├── WeatherModels.swift     # Data models (CurrentWeather, DayForecast, HourForecast)
│   └── ScreensaverPhase.swift  # Phase enum with durations
├── Services/
│   ├── WeatherService.swift    # WeatherKit + placeholder fallback
│   ├── LocationService.swift   # CLLocationManager wrapper
│   └── MusicService.swift      # AVPlayer streaming
├── Backgrounds/
│   ├── WeatherSceneFactory.swift  # Scene factory
│   ├── AnimatedWeatherBackground.swift  # SwiftUI SpriteView wrapper
│   ├── SunnyDayScene.swift     # Sun rays + lens flare
│   ├── ClearNightScene.swift   # Stars + moon + aurora
│   ├── CloudyScene.swift       # Parallax drifting clouds
│   ├── PartlyCloudyScene.swift # Sun + clouds
│   ├── RainScene.swift         # Rain streaks + splashes
│   ├── HeavyRainScene.swift    # Dense rain (extends RainScene)
│   ├── SnowScene.swift         # Snowflake particles
│   ├── ThunderstormScene.swift # Rain + lightning bolts
│   └── WindyHazeScene.swift    # Fog wisps + dust
├── Views/
│   ├── Main/
│   │   └── MainWeatherView.swift   # Root view + interactive mode
│   ├── Screensaver/
│   │   ├── ScreensaverView.swift   # Phase coordinator + timer
│   │   ├── WeeklyForecastView.swift
│   │   ├── DailyDetailView.swift
│   │   └── YouTubeFeedView.swift
│   └── Components/
│       ├── GlassCardView.swift
│       ├── WeatherIconView.swift
│       ├── TemperatureView.swift
│       ├── HourlyBarView.swift
│       └── DayRowView.swift
└── Utilities/
    └── WeatherGradients.swift  # Condition → gradient/color mapping
```

## Screensaver Rotation

| Phase | Duration | Content |
|-------|----------|---------|
| Weekly Forecast | 30s | Current conditions + 7-day overview |
| Daily Detail | 30s | Hourly forecast + humidity, UV, wind |
| Weather Nation | 120s | YouTube channel embedded via WKWebView |

Music volume automatically fades to 15% during the YouTube phase and returns to 65% for forecast phases.

## Fallback Behavior

If WeatherKit entitlement is not configured, the app falls back to realistic placeholder data so the UI can be previewed in the simulator without entitlement setup.
