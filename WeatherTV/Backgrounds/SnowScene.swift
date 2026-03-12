import SpriteKit

final class SnowScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.61, green: 0.69, blue: 0.78, alpha: 1)
        scaleMode = .resizeFill

        addSnowflakes(birthRate: 60, scale: 0.08)
        addSnowflakes(birthRate: 30, scale: 0.12)
        addSnowflakes(birthRate: 15, scale: 0.18)
        addGroundFog()
    }

    private func addSnowflakes(birthRate: CGFloat, scale: CGFloat) {
        let emitter = SKEmitterNode()
        emitter.particleLifetime = 5.0
        emitter.particleLifetimeRange = 2.0
        emitter.particleBirthRate = birthRate
        emitter.particleSpeed = 80
        emitter.particleSpeedRange = 40
        emitter.emissionAngle = .pi * 1.75
        emitter.emissionAngleRange = .pi * 0.15
        emitter.particleAlpha = 0.85
        emitter.particleAlphaRange = 0.15
        emitter.particleAlphaSpeed = -0.1
        emitter.particleScale = scale
        emitter.particleScaleRange = scale * 0.5
        emitter.particleRotation = 0
        emitter.particleRotationRange = .pi * 2
        emitter.particleRotationSpeed = CGFloat.random(in: -0.5...0.5)
        emitter.particleColorBlendFactor = 1.0
        emitter.particleColor = UIColor(white: 1.0, alpha: 1.0)
        emitter.particlePositionRange = CGVector(dx: size.width + 100, dy: 0)
        emitter.position = CGPoint(x: size.width / 2, y: size.height + 20)
        emitter.zPosition = 5
        emitter.particleTexture = makeSnowflakeTexture()
        addChild(emitter)
    }

    private func addGroundFog() {
        let fogEmitter = SKEmitterNode()
        fogEmitter.particleLifetime = 8
        fogEmitter.particleBirthRate = 5
        fogEmitter.particleSpeed = 25
        fogEmitter.particleSpeedRange = 15
        fogEmitter.emissionAngle = 0
        fogEmitter.emissionAngleRange = .pi
        fogEmitter.particleAlpha = 0.12
        fogEmitter.particleAlphaRange = 0.05
        fogEmitter.particleScale = 5.0
        fogEmitter.particleScaleRange = 2.5
        fogEmitter.particleScaleSpeed = 0.3
        fogEmitter.particleColor = UIColor(white: 1.0, alpha: 1)
        fogEmitter.particlePositionRange = CGVector(dx: size.width, dy: 0)
        fogEmitter.position = CGPoint(x: size.width / 2, y: 80)
        fogEmitter.zPosition = 3
        addChild(fogEmitter)
    }

    private func makeSnowflakeTexture() -> SKTexture {
        let sz: CGFloat = 20
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: sz, height: sz))
        let image = renderer.image { ctx in
            UIColor.white.setFill()
            let center = CGPoint(x: sz / 2, y: sz / 2)
            let path = UIBezierPath()
            for i in 0..<6 {
                let angle = CGFloat(i) * .pi / 3
                path.move(to: center)
                path.addLine(to: CGPoint(x: center.x + cos(angle) * 9, y: center.y + sin(angle) * 9))
            }
            path.lineWidth = 2
            UIColor.white.setStroke()
            path.stroke()
            let circle = UIBezierPath(arcCenter: center, radius: 2.5, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            UIColor.white.setFill()
            circle.fill()
        }
        return SKTexture(image: image)
    }
}
