import SwiftUI

/// Frosted glass card matching the iOS Weather app's card style.
struct GlassCardView<Content: View>: View {
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 24
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(.ultraThinMaterial)
            .cornerRadius(cornerRadius)
    }
}

/// Variation with a subtle colored tint
struct TintedGlassCard<Content: View>: View {
    var tintColor: Color = .white
    var tintOpacity: Double = 0.08
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 24
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(tintColor.opacity(tintOpacity))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}
