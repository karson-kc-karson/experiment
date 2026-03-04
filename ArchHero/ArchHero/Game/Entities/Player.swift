import SpriteKit

class Player: SKSpriteNode {

    var health: HealthComponent!
    var attackDamage: CGFloat = GameConfig.playerBaseAttack
    var attackSpeed: TimeInterval = GameConfig.playerAttackSpeed
    var moveSpeed: CGFloat = GameConfig.playerSpeed
    var projectileCount: Int = 1
    var pierceCount: Int = 0
    var critChance: CGFloat = 0.05
    var critMultiplier: CGFloat = 1.5
    var lifeSteal: CGFloat = 0
    var dodgeChance: CGFloat = 0
    var projectileSpeedMultiplier: CGFloat = 1.0
    var homingStrength: CGFloat = 0
    var multiShotAngle: CGFloat = 15
    var diagonalArrows: Bool = false
    var rearArrow: Bool = false
    var bouncyWall: Bool = false
    var shield: Int = 0

    // XP and leveling
    var currentXP: Int = 0
    var level: Int = 1
    var xpToNextLevel: Int = GameConfig.baseXPToLevel

    // Coins
    var coinsCollected: Int = 0

    // State
    var isMoving: Bool = false
    private var attackTimer: Timer?
    private var shieldNode: SKShapeNode?

    init() {
        let texture = SpriteGenerator.playerTexture(size: GameConfig.playerSize)
        super.init(texture: texture, color: .clear, size: CGSize(width: GameConfig.playerSize, height: GameConfig.playerSize))
        self.name = "player"
        self.zPosition = 100

        setupPhysics()
        health = HealthComponent(maxHP: GameConfig.playerBaseHP, owner: self, barWidth: 40)
        health.hideBar()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupPhysics() {
        let body = SKPhysicsBody(circleOfRadius: GameConfig.playerSize / 2 - 2)
        body.categoryBitMask = PhysicsCategory.player
        body.contactTestBitMask = PhysicsCategory.enemy | PhysicsCategory.enemyShot | PhysicsCategory.pickup | PhysicsCategory.boss
        body.collisionBitMask = PhysicsCategory.wall
        body.isDynamic = true
        body.allowsRotation = false
        body.friction = 0
        body.linearDamping = 0
        body.restitution = 0
        body.mass = 1.0
        self.physicsBody = body
    }

    func startAttacking(scene: GameScene) {
        stopAttacking()
        let wait = SKAction.wait(forDuration: attackSpeed)
        let shoot = SKAction.run { [weak self, weak scene] in
            guard let self = self, let scene = scene, !self.isMoving else { return }
            self.fireProjectiles(in: scene)
        }
        let sequence = SKAction.sequence([shoot, wait])
        run(SKAction.repeatForever(sequence), withKey: "attacking")
    }

    func stopAttacking() {
        removeAction(forKey: "attacking")
    }

    func fireProjectiles(in scene: GameScene) {
        guard let target = findNearestEnemy(in: scene) else { return }

        let dx = target.position.x - position.x
        let dy = target.position.y - position.y
        let angle = atan2(dy, dx)

        // Main projectile(s)
        let angles = calculateProjectileAngles(baseAngle: angle)
        for shotAngle in angles {
            let projectile = Projectile.playerArrow(
                damage: calculateDamage(),
                speed: GameConfig.arrowSpeed * projectileSpeedMultiplier,
                angle: shotAngle,
                pierce: pierceCount,
                homing: homingStrength,
                bouncy: bouncyWall
            )
            projectile.position = self.position
            scene.addChild(projectile)
            projectile.launch()
        }

        // Rear arrow
        if rearArrow {
            let rearProjectile = Projectile.playerArrow(
                damage: calculateDamage() * 0.5,
                speed: GameConfig.arrowSpeed * projectileSpeedMultiplier,
                angle: angle + .pi,
                pierce: pierceCount,
                homing: 0,
                bouncy: bouncyWall
            )
            rearProjectile.position = self.position
            scene.addChild(rearProjectile)
            rearProjectile.launch()
        }

        // Diagonal arrows
        if diagonalArrows {
            for offset: CGFloat in [CGFloat.pi / 4, -CGFloat.pi / 4] {
                let diagProjectile = Projectile.playerArrow(
                    damage: calculateDamage() * 0.6,
                    speed: GameConfig.arrowSpeed * projectileSpeedMultiplier,
                    angle: angle + offset,
                    pierce: 0,
                    homing: 0,
                    bouncy: bouncyWall
                )
                diagProjectile.position = self.position
                scene.addChild(diagProjectile)
                diagProjectile.launch()
            }
        }

        // Animation
        let recoil = SKAction.sequence([
            SKAction.scale(to: 0.9, duration: 0.05),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        run(recoil)
    }

    private func calculateProjectileAngles(baseAngle: CGFloat) -> [CGFloat] {
        var angles: [CGFloat] = []
        let count = projectileCount
        if count == 1 {
            angles.append(baseAngle)
        } else {
            let spreadRad = multiShotAngle * .pi / 180
            let totalSpread = spreadRad * CGFloat(count - 1)
            let startAngle = baseAngle - totalSpread / 2
            for i in 0..<count {
                angles.append(startAngle + spreadRad * CGFloat(i))
            }
        }
        return angles
    }

    func calculateDamage() -> CGFloat {
        let isCrit = CGFloat.random(in: 0...1) < critChance
        let baseDmg = attackDamage
        return isCrit ? baseDmg * critMultiplier : baseDmg
    }

    func findNearestEnemy(in scene: SKScene) -> SKNode? {
        var nearest: SKNode?
        var minDist: CGFloat = .infinity

        scene.enumerateChildNodes(withName: "enemy") { node, _ in
            let dist = hypot(node.position.x - self.position.x, node.position.y - self.position.y)
            if dist < minDist {
                minDist = dist
                nearest = node
            }
        }

        scene.enumerateChildNodes(withName: "boss") { node, _ in
            let dist = hypot(node.position.x - self.position.x, node.position.y - self.position.y)
            if dist < minDist {
                minDist = dist
                nearest = node
            }
        }

        return nearest
    }

    func gainXP(_ amount: Int) -> Bool {
        currentXP += amount
        if currentXP >= xpToNextLevel {
            currentXP -= xpToNextLevel
            level += 1
            xpToNextLevel = Int(Double(GameConfig.baseXPToLevel) * pow(GameConfig.xpLevelScale, Double(level - 1)))
            return true // Level up!
        }
        return false
    }

    func addShield() {
        shield += 1
        updateShieldVisual()
    }

    private func updateShieldVisual() {
        shieldNode?.removeFromParent()
        if shield > 0 {
            let node = SKShapeNode(circleOfRadius: GameConfig.playerSize / 2 + 6)
            node.strokeColor = .cyan
            node.lineWidth = 2
            node.fillColor = SKColor.cyan.withAlphaComponent(0.1)
            node.zPosition = 99
            node.name = "shieldVisual"
            addChild(node)
            shieldNode = node

            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.8),
                SKAction.scale(to: 1.0, duration: 0.8)
            ])
            node.run(SKAction.repeatForever(pulse))
        }
    }

    func hitShield() -> Bool {
        if shield > 0 {
            shield -= 1
            updateShieldVisual()
            return true
        }
        return false
    }

    func reset() {
        attackDamage = GameConfig.playerBaseAttack
        attackSpeed = GameConfig.playerAttackSpeed
        moveSpeed = GameConfig.playerSpeed
        projectileCount = 1
        pierceCount = 0
        critChance = 0.05
        critMultiplier = 1.5
        lifeSteal = 0
        dodgeChance = 0
        projectileSpeedMultiplier = 1.0
        homingStrength = 0
        multiShotAngle = 15
        diagonalArrows = false
        rearArrow = false
        bouncyWall = false
        shield = 0
        currentXP = 0
        level = 1
        xpToNextLevel = GameConfig.baseXPToLevel
        coinsCollected = 0
        health.setMaxHP(GameConfig.playerBaseHP, healFull: true)
        shieldNode?.removeFromParent()
        shieldNode = nil
    }
}
