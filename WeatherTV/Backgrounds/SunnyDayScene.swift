import SpriteKit

final class SunnyDayScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.11, green: 0.56, blue: 0.75, alpha: 1)
        scaleMode = .resizeFill

        addSun()
        addLensFlare()
        addAtmosphericHaze()
    }

    private func addSun() {
        let sunNode = SKShapeNode(circleOfRadius: 90)
        sunNode.fillColor = UIColor(red: 1.0, green: 0.95, blue: 0.6, alpha: 1.0)
        sunNode.strokeColor = UIColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 0.6)
        sunNode.lineWidth = 20
        sunNode.glowWidth = 40
        sunNode.position = CGPoint(x: size.width * 0.75, y: size.height * 0.78)
        sunNode.zPosition = 5
        addChild(sunNode)

        // Pulsing glow
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 2.0),
            SKAction.scale(to: 0.98, duration: 2.0)
        ])
        sunNode.run(SKAction.repeatForever(pulse))

        // Sun rays
        for i in 0..<12 {
            let angle = CGFloat(i) * .pi / 6
            let ray = SKShapeNode(rectOf: CGSize(width: 3, height: 60), cornerRadius: 2)
            ray.fillColor = UIColor(white: 1.0, alpha: 0.5)
            ray.strokeColor = .clear
            ray.position = CGPoint(
                x: sunNode.position.x + cos(angle) * 120,
                y: sunNode.position.y + sin(angle) * 120
            )
            ray.zRotation = angle + .pi / 2
            ray.zPosition = 4
            addChild(ray)

            let rotate = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.2, duration: 1.5),
                SKAction.fadeAlpha(to: 0.6, duration: 1.5)
            ])
            ray.run(SKAction.repeatForever(rotate))
        }
    }

    private func addLensFlare() {
        // Small lens flare spots
        let flarePositions: [(CGFloat, CGFloat, CGFloat)] = [
            (0.60, 0.70, 30),
            (0.50, 0.62, 20),
            (0.40, 0.54, 45),
            (0.30, 0.46, 15)
        ]

        for (x, y, radius) in flarePositions {
            let flare = SKShapeNode(circleOfRadius: radius)
            flare.fillColor = UIColor(white: 1.0, alpha: 0.15)
            flare.strokeColor = UIColor(white: 1.0, alpha: 0.05)
            flare.position = CGPoint(x: size.width * x, y: size.height * y)
            flare.zPosition = 6
            addChild(flare)

            let pulse = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.05, duration: 2.5),
                SKAction.fadeAlpha(to: 0.2, duration: 2.5)
            ])
            flare.run(SKAction.repeatForever(pulse))
        }
    }

    private func addAtmosphericHaze() {
        // Subtle haze particles rising from bottom
        let emitter = SKEmitterNode()
        emitter.particleLifetime = 6
        emitter.particleBirthRate = 3
        emitter.particleSpeed = 30
        emitter.particleSpeedRange = 20
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi / 4
        emitter.particleAlpha = 0.08
        emitter.particleAlphaRange = 0.04
        emitter.particleScale = 4.0
        emitter.particleScaleRange = 2.0
        emitter.particleScaleSpeed = 0.5
        emitter.particleColorBlendFactor = 1.0
        emitter.particleColor = UIColor(red: 1, green: 0.97, blue: 0.8, alpha: 1)
        emitter.particlePositionRange = CGVector(dx: size.width, dy: 0)
        emitter.position = CGPoint(x: size.width / 2, y: 0)
        emitter.zPosition = 3
        addChild(emitter)
    }
}
