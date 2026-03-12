import SpriteKit

final class ClearNightScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.06, green: 0.12, blue: 0.24, alpha: 1)
        scaleMode = .resizeFill

        addStars()
        addMoon()
        addAuroraGlow()
    }

    private func addStars() {
        // Layer 1: distant faint stars
        addStarLayer(count: 200, alphaRange: 0.2...0.5, radiusRange: 1.0...2.5, speed: 3.0)
        // Layer 2: brighter stars
        addStarLayer(count: 80, alphaRange: 0.5...0.9, radiusRange: 2.5...4.0, speed: 1.5)
        // Layer 3: bright highlight stars
        addStarLayer(count: 20, alphaRange: 0.8...1.0, radiusRange: 3.0...5.5, speed: 0.8)
    }

    private func addStarLayer(count: Int, alphaRange: ClosedRange<Double>, radiusRange: ClosedRange<Double>, speed: TimeInterval) {
        for _ in 0..<count {
            let radius = CGFloat.random(in: CGFloat(radiusRange.lowerBound)...CGFloat(radiusRange.upperBound))
            let star = SKShapeNode(circleOfRadius: radius)
            star.fillColor = UIColor(white: 1, alpha: CGFloat.random(in: CGFloat(alphaRange.lowerBound)...CGFloat(alphaRange.upperBound)))
            star.strokeColor = .clear
            star.position = CGPoint(x: .random(in: 0...size.width), y: .random(in: size.height * 0.3...size.height))
            star.zPosition = 2

            let twinkleDuration = Double.random(in: speed * 0.5 ... speed * 1.5)
            let twinkle = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.1...0.3), duration: twinkleDuration),
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.6...1.0), duration: twinkleDuration)
            ])
            star.run(SKAction.repeatForever(twinkle))
            addChild(star)
        }
    }

    private func addMoon() {
        // Full moon glow
        let glow = SKShapeNode(circleOfRadius: 80)
        glow.fillColor = UIColor(red: 0.9, green: 0.9, blue: 0.75, alpha: 0.08)
        glow.strokeColor = .clear
        glow.position = CGPoint(x: size.width * 0.78, y: size.height * 0.80)
        glow.zPosition = 4
        addChild(glow)

        let moon = SKShapeNode(circleOfRadius: 55)
        moon.fillColor = UIColor(red: 0.95, green: 0.95, blue: 0.85, alpha: 1.0)
        moon.strokeColor = UIColor(white: 1, alpha: 0.3)
        moon.lineWidth = 4
        moon.glowWidth = 20
        moon.position = CGPoint(x: size.width * 0.78, y: size.height * 0.80)
        moon.zPosition = 5
        addChild(moon)

        // Add subtle crater texture using small dark circles
        let craterData: [(CGFloat, CGFloat, CGFloat)] = [(-15, 10, 8), (20, -5, 5), (-5, -20, 6), (25, 18, 4)]
        for (dx, dy, r) in craterData {
            let crater = SKShapeNode(circleOfRadius: r)
            crater.fillColor = UIColor(red: 0.80, green: 0.80, blue: 0.70, alpha: 0.6)
            crater.strokeColor = .clear
            crater.position = CGPoint(x: moon.position.x + dx, y: moon.position.y + dy)
            crater.zPosition = 6
            addChild(crater)
        }

        // Gentle pulsing glow
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.04, duration: 3.0),
            SKAction.fadeAlpha(to: 0.12, duration: 3.0)
        ])
        glow.run(SKAction.repeatForever(pulse))
    }

    private func addAuroraGlow() {
        // Subtle horizontal aurora bands
        for i in 0..<3 {
            let band = SKShapeNode(rectOf: CGSize(width: size.width * 1.2, height: 60))
            band.fillColor = UIColor(
                red: CGFloat.random(in: 0.1...0.2),
                green: CGFloat.random(in: 0.4...0.7),
                blue: CGFloat.random(in: 0.5...0.8),
                alpha: 0.06
            )
            band.strokeColor = .clear
            band.position = CGPoint(x: size.width / 2, y: size.height * (0.5 + CGFloat(i) * 0.1))
            band.zPosition = 1
            band.zRotation = CGFloat.random(in: -0.05...0.05)
            addChild(band)

            let drift = SKAction.sequence([
                SKAction.moveBy(x: 30, y: 10, duration: 5),
                SKAction.moveBy(x: -30, y: -10, duration: 5)
            ])
            band.run(SKAction.repeatForever(drift))
        }
    }
}
