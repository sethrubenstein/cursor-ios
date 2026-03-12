import SpriteKit

final class HeavyRainScene: RainScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.17, green: 0.23, blue: 0.28, alpha: 1)
        scaleMode = .resizeFill

        // Heavier rain: more drops, more opaque
        addRaindrops(birthRate: 400, alpha: 0.60)
        addCloudOverlay()
        addSplashParticles()
        addDarkOverlay()
    }

    private func addDarkOverlay() {
        let overlay = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height))
        overlay.fillColor = UIColor(white: 0, alpha: 0.15)
        overlay.strokeColor = .clear
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = 1
        addChild(overlay)
    }
}
