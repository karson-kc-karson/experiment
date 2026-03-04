import SpriteKit

enum BossType: CaseIterable {
    case titan      // Big and slow, high HP
    case sorcerer   // Teleports and shoots patterns
    case berserker  // Fast, charges, enrages at low HP

    var color: SKColor {
        switch self {
        case .titan: return .systemRed
        case .sorcerer: return .systemPurple
        case .berserker: return .systemOrange
        }
    }
}

class BossEnemy: SKSpriteNode {

    var health: HealthComponent!
    var bossType: BossType
    var contactDamage: CGFloat
    var moveSpeed: CGFloat
    private var attackTimer: TimeInterval = 0
    private var specialTimer: TimeInterval = 0
    private var isEnraged: Bool = false
    private let chapter: Int

    init(type: BossType, chapter: Int) {
        self.bossType = type
        self.chapter = chapter

        let scale = pow(GameConfig.hpScalePerChapter, CGFloat(chapter - 1))
        let damageScale = pow(GameConfig.damageScalePerChapter, CGFloat(chapter - 1))
        self.contactDamage = GameConfig.enemyBaseDamage * GameConfig.bossDamageMultiplier * damageScale
        self.moveSpeed = GameConfig.enemySpeed * 0.7

        let bossSize = GameConfig.enemySize * GameConfig.bossSizeMultiplier
        let size = CGSize(width: bossSize, height: bossSize)
        let texture = SpriteGenerator.bossTexture(type: type, size: bossSize)
        super.init(texture: texture, color: .clear, size: size)

        self.name = "boss"
        self.zPosition = 95

        let hp = GameConfig.enemyBaseHP * GameConfig.bossHPMultiplier * scale
        setupPhysics(bossSize: bossSize)
        health = HealthComponent(maxHP: hp, owner: self, barWidth: 60)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupPhysics(bossSize: CGFloat) {
        let body = SKPhysicsBody(circleOfRadius: bossSize / 2 - 4)
        body.categoryBitMask = PhysicsCategory.boss
        body.contactTestBitMask = PhysicsCategory.playerShot | PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.wall
        body.isDynamic = true
        body.allowsRotation = false
        body.friction = 0
        body.linearDamping = 2.0
        body.restitution = 0.2
        body.mass = 5.0
        self.physicsBody = body
    }

    func update(deltaTime: TimeInterval, playerPosition: CGPoint, scene: GameScene) {
        let dx = playerPosition.x - position.x
        let dy = playerPosition.y - position.y
        let distance = hypot(dx, dy)
        let angle = atan2(dy, dx)

        // Check for enrage
        if !isEnraged && health.healthPercent < 0.3 {
            enrage()
        }

        attackTimer += deltaTime
        specialTimer += deltaTime
        let speedMult: CGFloat = isEnraged ? 1.5 : 1.0

        switch bossType {
        case .titan:
            moveTowardPlayer(dx: dx, dy: dy, distance: distance, speed: moveSpeed * speedMult)
            if attackTimer >= (isEnraged ? 1.5 : 2.5) {
                attackTimer = 0
                titanAttack(angle: angle, scene: scene)
            }

        case .sorcerer:
            if distance < 180 {
                moveAwayFromPlayer(dx: dx, dy: dy, distance: distance, speed: moveSpeed * 1.2)
            }
            if attackTimer >= (isEnraged ? 1.0 : 1.8) {
                attackTimer = 0
                sorcererAttack(angle: angle, scene: scene)
            }
            if specialTimer >= (isEnraged ? 4.0 : 6.0) {
                specialTimer = 0
                teleport(in: scene)
            }

        case .berserker:
            let berserkerSpeed = moveSpeed * (isEnraged ? 2.5 : 1.5)
            moveTowardPlayer(dx: dx, dy: dy, distance: distance, speed: berserkerSpeed)
            if attackTimer >= (isEnraged ? 0.8 : 1.5) {
                attackTimer = 0
                berserkerAttack(angle: angle, scene: scene)
            }
        }
    }

    private func moveTowardPlayer(dx: CGFloat, dy: CGFloat, distance: CGFloat, speed: CGFloat) {
        guard distance > 0 else { return }
        let vx = (dx / distance) * speed
        let vy = (dy / distance) * speed
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)
    }

    private func moveAwayFromPlayer(dx: CGFloat, dy: CGFloat, distance: CGFloat, speed: CGFloat) {
        guard distance > 0 else { return }
        let vx = -(dx / distance) * speed
        let vy = -(dy / distance) * speed
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)
    }

    private func titanAttack(angle: CGFloat, scene: GameScene) {
        // Shoot 3 projectiles in a spread
        for offset: CGFloat in [-0.3, 0, 0.3] {
            let proj = Projectile.enemyShot(damage: contactDamage, speed: 200, angle: angle + offset)
            proj.position = self.position
            scene.addChild(proj)
            proj.launch()
        }
    }

    private func sorcererAttack(angle: CGFloat, scene: GameScene) {
        // Shoot ring of projectiles
        let count = isEnraged ? 12 : 8
        for i in 0..<count {
            let a = (CGFloat(i) / CGFloat(count)) * .pi * 2
            let proj = Projectile.enemyShot(damage: contactDamage * 0.6, speed: 180, angle: a)
            proj.position = self.position
            scene.addChild(proj)
            proj.launch()
        }
    }

    private func berserkerAttack(angle: CGFloat, scene: GameScene) {
        // Quick shots toward player
        let proj = Projectile.enemyShot(damage: contactDamage * 0.8, speed: 350, angle: angle)
        proj.position = self.position
        scene.addChild(proj)
        proj.launch()
    }

    private func teleport(in scene: GameScene) {
        let sceneSize = scene.size
        let margin: CGFloat = 60

        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let move = SKAction.run { [weak self] in
            self?.position = CGPoint(
                x: CGFloat.random(in: margin...(sceneSize.width - margin)),
                y: CGFloat.random(in: margin...(sceneSize.height - margin))
            )
        }
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)
        run(SKAction.sequence([fadeOut, move, fadeIn]))
    }

    private func enrage() {
        isEnraged = true
        let pulse = SKAction.sequence([
            SKAction.colorize(with: .red, colorBlendFactor: 0.5, duration: 0.2),
            SKAction.colorize(withColorBlendFactor: 0.2, duration: 0.2)
        ])
        run(SKAction.repeatForever(pulse), withKey: "enrage")

        let grow = SKAction.scale(to: 1.15, duration: 0.3)
        run(grow)
    }
}
