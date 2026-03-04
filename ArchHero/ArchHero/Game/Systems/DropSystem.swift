import SpriteKit

enum DropType {
    case health
    case coin
    case xpOrb

    var color: SKColor {
        switch self {
        case .health: return .systemGreen
        case .coin: return .systemYellow
        case .xpOrb: return .systemCyan
        }
    }
}

class DropSystem {

    static func spawnDrops(at position: CGPoint, in scene: SKScene, isBoss: Bool = false) {
        // Always drop XP
        let xpOrb = createDrop(type: .xpOrb, at: position)
        scene.addChild(xpOrb)
        animateDrop(xpOrb, from: position)

        // Always drop coins
        let coinCount = isBoss ? GameConfig.coinsPerBossKill : GameConfig.coinsPerKill
        for i in 0..<coinCount {
            let coin = createDrop(type: .coin, at: position)
            scene.addChild(coin)
            let delay = Double(i) * 0.05
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                animateDrop(coin, from: position)
            }
        }

        // Chance for health drop
        if Double.random(in: 0...1) < GameConfig.healthDropChance || isBoss {
            let healthDrop = createDrop(type: .health, at: position)
            scene.addChild(healthDrop)
            animateDrop(healthDrop, from: position)
        }
    }

    private static func createDrop(type: DropType, at position: CGPoint) -> SKNode {
        let node: SKShapeNode

        switch type {
        case .health:
            node = SKShapeNode(rectOf: CGSize(width: 12, height: 12), cornerRadius: 2)
            node.fillColor = type.color
            node.strokeColor = .white
            node.lineWidth = 1

            let cross1 = SKShapeNode(rectOf: CGSize(width: 8, height: 3))
            cross1.fillColor = .white
            cross1.strokeColor = .clear
            node.addChild(cross1)
            let cross2 = SKShapeNode(rectOf: CGSize(width: 3, height: 8))
            cross2.fillColor = .white
            cross2.strokeColor = .clear
            node.addChild(cross2)

        case .coin:
            node = SKShapeNode(circleOfRadius: 6)
            node.fillColor = type.color
            node.strokeColor = .orange
            node.lineWidth = 1

        case .xpOrb:
            node = SKShapeNode(circleOfRadius: 5)
            node.fillColor = type.color
            node.strokeColor = .systemTeal
            node.lineWidth = 1
        }

        node.name = "drop_\(type)"
        node.position = position
        node.zPosition = 50

        let body = SKPhysicsBody(circleOfRadius: 10)
        body.categoryBitMask = PhysicsCategory.pickup
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        body.isDynamic = false
        node.physicsBody = body

        // Auto-remove after 15 seconds
        let expire = SKAction.sequence([
            SKAction.wait(forDuration: 12),
            SKAction.repeat(SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.2),
                SKAction.fadeIn(withDuration: 0.2)
            ]), count: 5),
            SKAction.removeFromParent()
        ])
        node.run(expire)

        return node
    }

    private static func animateDrop(_ node: SKNode, from position: CGPoint) {
        let offsetX = CGFloat.random(in: -30...30)
        let offsetY = CGFloat.random(in: -30...30)
        node.position = position

        let scatter = SKAction.moveBy(x: offsetX, y: offsetY, duration: 0.3)
        scatter.timingMode = .easeOut
        node.run(scatter)

        // Gentle bob animation
        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 0.5),
            SKAction.moveBy(x: 0, y: -3, duration: 0.5)
        ])
        node.run(SKAction.repeatForever(bob))
    }

    static func collectDrop(node: SKNode, player: Player, scene: SKScene) {
        guard let name = node.name else { return }

        if name.contains("health") {
            player.health.heal(GameConfig.healthDropAmount)
            DamageNumbers.showHeal(amount: GameConfig.healthDropAmount, at: player.position, in: scene)
        } else if name.contains("coin") {
            player.coinsCollected += 1
        } else if name.contains("xpOrb") {
            let didLevel = player.gainXP(GameConfig.xpPerKill)
            DamageNumbers.showXP(amount: GameConfig.xpPerKill, at: node.position, in: scene)
            if didLevel {
                NotificationCenter.default.post(name: .playerLeveledUp, object: nil)
            }
        }

        // Collect animation
        let moveToPlayer = SKAction.move(to: player.position, duration: 0.15)
        moveToPlayer.timingMode = .easeIn
        let shrink = SKAction.scale(to: 0, duration: 0.15)
        let group = SKAction.group([moveToPlayer, shrink])
        node.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }
}

extension Notification.Name {
    static let playerLeveledUp = Notification.Name("playerLeveledUp")
}
