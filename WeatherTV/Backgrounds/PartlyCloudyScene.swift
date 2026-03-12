import SpriteKit

final class PartlyCloudyScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.29, green: 0.56, blue: 0.77, alpha: 1)
        scaleMode = .resizeFill

        addSun()
        addClouds()
    }

    private func addSun() {
        let sun = SKShapeNode(circleOfRadius: 70)
        sun.fillColor = UIColor(red: 1.0, green: 0.93, blue: 0.55, alpha: 1.0)
        sun.strokeColor = UIColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 0.5)
        sun.lineWidth = 18
        sun.glowWidth = 30
        sun.position = CGPoint(x: size.width * 0.78, y: size.height * 0.78)
        sun.zPosition = 3
        addChild(sun)

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.04, duration: 2.5),
            SKAction.scale(to: 0.98, duration: 2.5)
        ])
        sun.run(SKAction.repeatForever(pulse))
    }

    private func addClouds() {
        // Reuse CloudyScene logic for 2 cloud layers
        let cloudyScene = CloudyScene(size: size)
        cloudyScene.addCloudLayer(count: 3, yRange: 0.55...0.85, speed: 45, alpha: 0.55, scale: 1.5)
        cloudyScene.addCloudLayer(count: 2, yRange: 0.65...0.90, speed: 30, alpha: 0.70, scale: 1.1)
        for child in cloudyScene.children {
            let copy = child.copy() as! SKNode
            addChild(copy)
        }
    }
}
