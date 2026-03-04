import SpriteKit

class ParticleEffects {

    static func deathExplosion(at position: CGPoint, in scene: SKScene, color: SKColor = .red) {
        let particleCount = 8
        for _ in 0..<particleCount {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            particle.fillColor = color
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 200
            scene.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 20...50)
            let duration = Double.random(in: 0.2...0.5)

            let move = SKAction.moveBy(
                x: cos(angle) * distance,
                y: sin(angle) * distance,
                duration: duration
            )
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: duration)
            let shrink = SKAction.scale(to: 0, duration: duration)
            let group = SKAction.group([move, fade, shrink])

            particle.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    static func hitSpark(at position: CGPoint, in scene: SKScene) {
        for _ in 0..<4 {
            let spark = SKShapeNode(rectOf: CGSize(width: 3, height: 3))
            spark.fillColor = .white
            spark.strokeColor = .clear
            spark.position = position
            spark.zPosition = 200
            scene.addChild(spark)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 10...20)
            let duration = Double.random(in: 0.1...0.2)

            let move = SKAction.moveBy(
                x: cos(angle) * distance,
                y: sin(angle) * distance,
                duration: duration
            )
            let fade = SKAction.fadeOut(withDuration: duration)
            let group = SKAction.group([move, fade])
            spark.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    static func levelUpEffect(on node: SKNode, in scene: SKScene) {
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = .systemYellow
        ring.lineWidth = 3
        ring.fillColor = .clear
        ring.position = node.position
        ring.zPosition = 300
        scene.addChild(ring)

        let expand = SKAction.scale(to: 5, duration: 0.5)
        expand.timingMode = .easeOut
        let fade = SKAction.fadeOut(withDuration: 0.5)
        let group = SKAction.group([expand, fade])
        ring.run(SKAction.sequence([group, SKAction.removeFromParent()]))

        // Sparkles
        for _ in 0..<12 {
            let star = SKLabelNode(text: "★")
            star.fontSize = 12
            star.fontColor = .systemYellow
            star.position = node.position
            star.zPosition = 301
            scene.addChild(star)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 30...60)
            let move = SKAction.moveBy(
                x: cos(angle) * distance,
                y: sin(angle) * distance,
                duration: 0.6
            )
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.6)
            let group = SKAction.group([move, fade])
            star.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    static func portalEffect(at position: CGPoint, in scene: SKScene) {
        let portal = SKShapeNode(circleOfRadius: 25)
        portal.strokeColor = .systemBlue
        portal.lineWidth = 3
        portal.fillColor = SKColor.systemBlue.withAlphaComponent(0.2)
        portal.position = position
        portal.zPosition = 60
        portal.name = "portal"
        scene.addChild(portal)

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.5),
            SKAction.scale(to: 0.9, duration: 0.5)
        ])
        portal.run(SKAction.repeatForever(pulse))

        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 3)
        portal.run(SKAction.repeatForever(rotate))
    }

    static func screenShake(scene: SKScene, intensity: CGFloat = 5, duration: TimeInterval = 0.2) {
        let shakeCount = Int(duration / 0.03)
        var actions: [SKAction] = []

        for _ in 0..<shakeCount {
            let dx = CGFloat.random(in: -intensity...intensity)
            let dy = CGFloat.random(in: -intensity...intensity)
            actions.append(SKAction.moveBy(x: dx, y: dy, duration: 0.03))
        }
        actions.append(SKAction.move(to: .zero, duration: 0.03))

        scene.childNode(withName: "gameLayer")?.run(SKAction.sequence(actions))
    }
}
