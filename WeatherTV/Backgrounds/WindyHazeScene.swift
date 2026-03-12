import SpriteKit

final class WindyHazeScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.55, green: 0.61, blue: 0.66, alpha: 1)
        scaleMode = .resizeFill

        addHazeParticles()
        addDustStreaks()
    }

    private func addHazeParticles() {
        // Horizontal drifting haze clouds
        for i in 0..<8 {
            let fogBlob = SKShapeNode(ellipseOf: CGSize(width: CGFloat.random(in: 300...600), height: CGFloat.random(in: 80...160)))
            fogBlob.fillColor = UIColor(white: 0.9, alpha: CGFloat.random(in: 0.06...0.14))
            fogBlob.strokeColor = .clear
            fogBlob.position = CGPoint(
                x: CGFloat.random(in: -200...CGFloat(size.width + 200)),
                y: size.height * CGFloat.random(in: 0.1...0.9)
            )
            fogBlob.zPosition = CGFloat(i) * 0.5 + 2
            addChild(fogBlob)

            let speed: CGFloat = CGFloat.random(in: 80...180)
            let duration = Double((size.width + 800) / speed)
            let drift = SKAction.sequence([
                SKAction.moveBy(x: size.width + 800, y: CGFloat.random(in: -30...30), duration: duration),
                SKAction.moveTo(x: -400, duration: 0)
            ])
            fogBlob.run(SKAction.repeatForever(drift))
        }
    }

    private func addDustStreaks() {
        let emitter = SKEmitterNode()
        emitter.particleLifetime = 3.0
        emitter.particleLifetimeRange = 1.0
        emitter.particleBirthRate = 20
        emitter.particleSpeed = 300
        emitter.particleSpeedRange = 100
        emitter.emissionAngle = 0  // horizontal
        emitter.emissionAngleRange = 0.3
        emitter.particleAlpha = 0.15
        emitter.particleAlphaRange = 0.1
        emitter.particleAlphaSpeed = -0.05
        emitter.particleScale = 0.15
        emitter.particleScaleRange = 0.1
        emitter.particleColor = UIColor(red: 0.85, green: 0.82, blue: 0.75, alpha: 1)
        emitter.particlePositionRange = CGVector(dx: 0, dy: size.height)
        emitter.position = CGPoint(x: -20, y: size.height / 2)
        emitter.zPosition = 5
        addChild(emitter)
    }
}
