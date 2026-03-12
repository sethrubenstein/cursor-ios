import SpriteKit

final class ThunderstormScene: HeavyRainScene {
    private var lightningTimer: Timer?

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.11, green: 0.14, blue: 0.18, alpha: 1)
        scaleMode = .resizeFill

        addRaindrops(birthRate: 350, alpha: 0.55)
        addCloudOverlay()
        addSplashParticles()
        scheduleLightning()
    }

    override func willMove(from view: SKView) {
        lightningTimer?.invalidate()
        lightningTimer = nil
    }

    private func scheduleLightning() {
        triggerLightning()
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2...5)) { [weak self] in
            self?.scheduleLightning()
        }
    }

    private func triggerLightning() {
        guard let view = view else { return }

        // White flash over entire screen
        let flash = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height))
        flash.fillColor = UIColor(white: 1, alpha: 0.0)
        flash.strokeColor = .clear
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 20
        addChild(flash)

        let flashSeq = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.45, duration: 0.05),
            SKAction.fadeAlpha(to: 0.0, duration: 0.08),
            SKAction.fadeAlpha(to: 0.30, duration: 0.04),
            SKAction.fadeAlpha(to: 0.0, duration: 0.15),
            SKAction.removeFromParent()
        ])
        flash.run(flashSeq)

        // Draw a lightning bolt
        addLightningBolt()
    }

    private func addLightningBolt() {
        let startX = CGFloat.random(in: size.width * 0.2...size.width * 0.8)
        let path = CGMutablePath()
        var x = startX
        var y = size.height
        path.move(to: CGPoint(x: x, y: y))

        while y > 0 {
            x += CGFloat.random(in: -80...80)
            y -= CGFloat.random(in: 60...140)
            path.addLine(to: CGPoint(x: max(50, min(size.width - 50, x)), y: max(0, y)))
        }

        let bolt = SKShapeNode(path: path)
        bolt.strokeColor = UIColor(red: 0.85, green: 0.90, blue: 1.0, alpha: 0.9)
        bolt.lineWidth = 3
        bolt.glowWidth = 8
        bolt.zPosition = 15
        addChild(bolt)

        let fade = SKAction.sequence([
            SKAction.wait(forDuration: 0.12),
            SKAction.fadeOut(withDuration: 0.25),
            SKAction.removeFromParent()
        ])
        bolt.run(fade)
    }
}
