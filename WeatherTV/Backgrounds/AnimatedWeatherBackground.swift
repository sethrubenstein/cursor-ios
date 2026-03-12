import SwiftUI
import SpriteKit

/// Full-screen animated weather background using SpriteKit.
/// Crossfades between scenes when the condition changes.
struct AnimatedWeatherBackground: View {
    let condition: WeatherConditionType

    var body: some View {
        ZStack {
            // SpriteKit scene layer
            SpriteView(
                scene: WeatherSceneFactory.scene(for: condition),
                options: [.allowsTransparency]
            )
            .ignoresSafeArea()
            .id(condition)  // Forces scene recreation on condition change
            .transition(.opacity)
            .animation(.easeInOut(duration: 1.5), value: condition)

            // Subtle bottom gradient for text readability
            LinearGradient(
                colors: [
                    Color.black.opacity(0.0),
                    Color.black.opacity(0.25),
                    Color.black.opacity(0.55)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Preview Helper
#if DEBUG
struct AnimatedWeatherBackground_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AnimatedWeatherBackground(condition: .clearDay)
                .previewDisplayName("Sunny Day")
            AnimatedWeatherBackground(condition: .clearNight)
                .previewDisplayName("Clear Night")
            AnimatedWeatherBackground(condition: .rain)
                .previewDisplayName("Rain")
            AnimatedWeatherBackground(condition: .thunderstorm)
                .previewDisplayName("Thunderstorm")
        }
    }
}
#endif
