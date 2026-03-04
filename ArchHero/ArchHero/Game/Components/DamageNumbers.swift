import SpriteKit

class DamageNumbers {

    static func show(damage: CGFloat, at position: CGPoint, in scene: SKScene, isCrit: Bool = false) {
        let damageText = String(Int(damage))

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = isCrit ? "\(damageText)!" : damageText
        label.fontSize = isCrit ? 20 : 14
        label.fontColor = isCrit ? .systemYellow : .white
        label.position = position
        label.zPosition = 500

        let offset = CGFloat.random(in: -15...15)

        let moveUp = SKAction.moveBy(x: offset, y: 40, duration: 0.6)
        moveUp.timingMode = .easeOut
        let fadeOut = SKAction.fadeOut(withDuration: 0.4)
        let scaleUp = SKAction.scale(to: isCrit ? 1.5 : 1.2, duration: 0.15)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.45)
        let scaleSeq = SKAction.sequence([scaleUp, scaleDown])

        let group = SKAction.group([moveUp, fadeOut, scaleSeq])
        let remove = SKAction.removeFromParent()

        scene.addChild(label)
        label.run(SKAction.sequence([group, remove]))
    }

    static func showHeal(amount: CGFloat, at position: CGPoint, in scene: SKScene) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = "+\(Int(amount))"
        label.fontSize = 16
        label.fontColor = .systemGreen
        label.position = position
        label.zPosition = 500

        let moveUp = SKAction.moveBy(x: 0, y: 35, duration: 0.5)
        moveUp.timingMode = .easeOut
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let group = SKAction.group([moveUp, fadeOut])
        let remove = SKAction.removeFromParent()

        scene.addChild(label)
        label.run(SKAction.sequence([group, remove]))
    }

    static func showXP(amount: Int, at position: CGPoint, in scene: SKScene) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = "+\(amount) XP"
        label.fontSize = 12
        label.fontColor = .systemCyan
        label.position = CGPoint(x: position.x, y: position.y + 15)
        label.zPosition = 500

        let moveUp = SKAction.moveBy(x: 0, y: 25, duration: 0.5)
        moveUp.timingMode = .easeOut
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let group = SKAction.group([moveUp, fadeOut])
        let remove = SKAction.removeFromParent()

        scene.addChild(label)
        label.run(SKAction.sequence([group, remove]))
    }
}
