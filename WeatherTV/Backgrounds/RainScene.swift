import SpriteKit

final class RainScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.30, green: 0.35, blue: 0.41, alpha: 1)
        scaleMode = .resizeFill

        addRaindrops(birthRate: 180, alpha: 0.45)
        addCloudOverlay()
        addSplashParticles()
    }

    func addRaindrops(birthRate: CGFloat, alpha: CGFloat) {
        let emitter = SKEmitterNode()
        emitter.particleLifetime = 1.0
        emitter.particleLifetimeRange = 0.3
        emitter.particleBirthRate = birthRate
        emitter.particleSpeed = 900
        emitter.particleSpeedRange = 150
        // Slightly angled rain
        emitter.emissionAngle = .pi * 1.65
        emitter.emissionAngleRange = 0.08
        emitter.particleAlpha = alpha
        emitter.particleAlphaRange = 0.15
        emitter.particleAlphaSpeed = -0.3
        emitter.particleScale = 0.04
        emitter.particleScaleRange = 0.02
        emitter.particleColorBlendFactor = 1.0
        emitter.particleColor = UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 1.0)
        emitter.particlePositionRange = CGVector(dx: size.width + 200, dy: 0)
        emitter.position = CGPoint(x: size.width / 2, y: size.height + 20)
        emitter.zPosition = 5

        // Simulate raindrop as a thin elongated rect using SKTexture
        emitter.particleTexture = makeRaindropTexture()
        addChild(emitter)
    }

    func addCloudOverlay() {
        let overlay = SKShapeNode(rectOf: CGSize(width: size.width * 1.2, height: size.height * 0.4))
        overlay.fillColor = UIColor(white: 0.3, alpha: 0.3)
        overlay.strokeColor = .clear
        overlay.position = CGPoint(x: size.width / 2, y: size.height * 0.85)
        overlay.zPosition = 2
        addChild(overlay)
    }

    func addSplashParticles() {
        let splash = SKEmitterNode()
        splash.particleLifetime = 0.4
        splash.particleBirthRate = 40
        splash.particleSpeed = 80
        splash.particleSpeedRange = 60
        splash.emissionAngle = .pi / 2
        splash.emissionAngleRange = .pi
        splash.particleAlpha = 0.3
        splash.particleAlphaSpeed = -1.0
        splash.particleScale = 0.02
        splash.particleScaleRange = 0.01
        splash.particleColor = UIColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 1)
        splash.particlePositionRange = CGVector(dx: size.width, dy: 0)
        splash.position = CGPoint(x: size.width / 2, y: 5)
        splash.zPosition = 6
        addChild(splash)
    }

    private func makeRaindropTexture() -> SKTexture {
        let size = CGSize(width: 2, height: 20)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 0.8).setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 1).fill()
        }
        return SKTexture(image: image)
    }
}
