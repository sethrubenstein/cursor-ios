import SwiftUI

/// Animated SF Symbol weather icon matching the iOS Weather app's icon style.
struct WeatherIconView: View {
    let condition: WeatherConditionType
    var size: CGFloat = 44
    var animated: Bool = true

    @State private var isAnimating = false

    var body: some View {
        Image(systemName: condition.symbolName)
            .symbolRenderingMode(.multicolor)
            .font(.system(size: size))
            .symbolEffect(.pulse, isActive: animated && isAnimating)
            .scaleEffect(isAnimating ? 1.05 : 1.0)
            .animation(
                animated ? .easeInOut(duration: 2.0).repeatForever(autoreverses: true) : .default,
                value: isAnimating
            )
            .onAppear {
                if animated { isAnimating = true }
            }
    }
}

/// Large hero weather icon for the main forecast display
struct HeroWeatherIconView: View {
    let condition: WeatherConditionType
    var size: CGFloat = 100

    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Image(systemName: condition.symbolName)
            .symbolRenderingMode(.multicolor)
            .font(.system(size: size))
            .rotationEffect(.degrees(rotationForCondition))
            .scaleEffect(scale)
            .onAppear {
                startAnimation()
            }
    }

    private var rotationForCondition: Double {
        // Only some conditions have rotation animations
        switch condition {
        case .clearDay: return rotation
        default: return 0
        }
    }

    private func startAnimation() {
        switch condition {
        case .clearDay:
            // Gentle rotation for sun
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        default:
            // Gentle pulse
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                scale = 1.06
            }
        }
    }
}
