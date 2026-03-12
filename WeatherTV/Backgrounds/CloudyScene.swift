import SpriteKit

final class CloudyScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.34, green: 0.38, blue: 0.43, alpha: 1)
        scaleMode = .resizeFill

        addCloudLayers()
    }

    func addCloudLayers() {
        // Three parallax layers: far (slow), mid (medium), near (fast)
        addCloudLayer(count: 4, yRange: 0.7...0.95, speed: 60, alpha: 0.25, scale: 2.2)
        addCloudLayer(count: 5, yRange: 0.5...0.80, speed: 45, alpha: 0.40, scale: 1.6)
        addCloudLayer(count: 4, yRange: 0.6...0.75, speed: 30, alpha: 0.55, scale: 1.1)
    }

    func addCloudLayer(count: Int, yRange: ClosedRange<CGFloat>, speed: CGFloat, alpha: CGFloat, scale: CGFloat) {
        for i in 0..<count {
            let cloud = makeCloud(alpha: alpha)
            cloud.xScale = scale
            cloud.yScale = scale * 0.6
            let startX = size.width * (CGFloat(i) / CGFloat(count)) + CGFloat.random(in: -50...50)
            cloud.position = CGPoint(
                x: startX,
                y: size.height * CGFloat.random(in: yRange.lowerBound...yRange.upperBound)
            )
            cloud.zPosition = CGFloat(count) - CGFloat(i) * 0.1
            addChild(cloud)

            let duration = Double(size.width / speed) * Double.random(in: 0.8...1.2)
            let drift = SKAction.sequence([
                SKAction.moveBy(x: size.width + 400, y: CGFloat.random(in: -15...15), duration: duration),
                SKAction.moveTo(x: -400, duration: 0)
            ])
            cloud.run(SKAction.repeatForever(drift))
        }
    }

    private func makeCloud(alpha: CGFloat) -> SKNode {
        let node = SKNode()
        // Compose cloud from overlapping circles
        let blobData: [(CGFloat, CGFloat, CGFloat)] = [
            (0, 0, 55), (60, 15, 45), (-55, 10, 40), (110, 0, 38), (-100, 5, 35),
            (30, -15, 30), (-20, -10, 35)
        ]
        for (dx, dy, r) in blobData {
            let blob = SKShapeNode(circleOfRadius: r)
            blob.fillColor = UIColor(white: 0.88, alpha: alpha)
            blob.strokeColor = .clear
            blob.position = CGPoint(x: dx, y: dy)
            node.addChild(blob)
        }
        return node
    }
}
