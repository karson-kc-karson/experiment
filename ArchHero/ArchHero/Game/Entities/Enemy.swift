import SpriteKit

enum EnemyType: CaseIterable {
    case melee      // Walks toward player
    case ranged     // Shoots at player
    case charger    // Charges at player quickly
    case splitter   // Splits into smaller enemies on death
    case bomber     // Explodes on contact
    case sniper     // Slow but high damage ranged

    var color: SKColor {
        switch self {
        case .melee: return .systemRed
        case .ranged: return .systemPurple
        case .charger: return .systemOrange
        case .splitter: return .systemGreen
        case .bomber: return .systemYellow
        case .sniper: return .magenta
        }
    }

    var speed: CGFloat {
        switch self {
        case .melee: return GameConfig.enemySpeed
        case .ranged: return GameConfig.enemySpeed * 0.6
        case .charger: return GameConfig.enemySpeed * 2.0
        case .splitter: return GameConfig.enemySpeed * 0.8
        case .bomber: return GameConfig.enemySpeed * 1.3
        case .sniper: return GameConfig.enemySpeed * 0.4
        }
    }

    var hpMultiplier: CGFloat {
        switch self {
        case .melee: return 1.0
        case .ranged: return 0.8
        case .charger: return 0.7
        case .splitter: return 1.5
        case .bomber: return 0.5
        case .sniper: return 0.6
        }
    }

    var contactDamage: CGFloat {
        switch self {
        case .melee: return GameConfig.enemyBaseDamage
        case .ranged: return GameConfig.enemyBaseDamage * 0.5
        case .charger: return GameConfig.enemyBaseDamage * 1.5
        case .splitter: return GameConfig.enemyBaseDamage * 0.8
        case .bomber: return GameConfig.enemyBaseDamage * 2.0
        case .sniper: return GameConfig.enemyBaseDamage * 0.3
        }
    }
}

class Enemy: SKSpriteNode {

    var health: HealthComponent!
    var enemyType: EnemyType
    var contactDamage: CGFloat
    var moveSpeed: CGFloat
    private var shootTimer: TimeInterval = 0
    private var shootInterval: TimeInterval = 2.0
    private var chapterScale: CGFloat = 1.0

    init(type: EnemyType, chapter: Int) {
        self.enemyType = type
        self.chapterScale = pow(GameConfig.hpScalePerChapter, CGFloat(chapter - 1))
        self.contactDamage = type.contactDamage * pow(GameConfig.damageScalePerChapter, CGFloat(chapter - 1))
        self.moveSpeed = type.speed

        let size = CGSize(width: GameConfig.enemySize, height: GameConfig.enemySize)
        let texture = SpriteGenerator.enemyTexture(type: type, size: GameConfig.enemySize)
        super.init(texture: texture, color: .clear, size: size)

        self.name = "enemy"
        self.zPosition = 90

        let hp = GameConfig.enemyBaseHP * type.hpMultiplier * chapterScale
        setupPhysics()
        health = HealthComponent(maxHP: hp, owner: self, barWidth: 25)

        if type == .ranged || type == .sniper {
            shootInterval = type == .sniper ? 3.0 : 2.0
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupPhysics() {
        let body = SKPhysicsBody(circleOfRadius: GameConfig.enemySize / 2 - 2)
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.playerShot | PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.wall | PhysicsCategory.enemy
        body.isDynamic = true
        body.allowsRotation = false
        body.friction = 0
        body.linearDamping = 2.0
        body.restitution = 0.2
        body.mass = 0.5
        self.physicsBody = body
    }

    func update(deltaTime: TimeInterval, playerPosition: CGPoint, scene: GameScene) {
        let dx = playerPosition.x - position.x
        let dy = playerPosition.y - position.y
        let distance = hypot(dx, dy)

        switch enemyType {
        case .melee, .bomber, .splitter:
            moveTowardPlayer(dx: dx, dy: dy, distance: distance)

        case .ranged:
            if distance > 150 {
                moveTowardPlayer(dx: dx, dy: dy, distance: distance)
            } else if distance < 100 {
                moveAwayFromPlayer(dx: dx, dy: dy, distance: distance)
            }
            shootTimer += deltaTime
            if shootTimer >= shootInterval {
                shootTimer = 0
                shootAtPlayer(angle: atan2(dy, dx), scene: scene)
            }

        case .charger:
            moveTowardPlayer(dx: dx, dy: dy, distance: distance, speedMultiplier: distance < 200 ? 1.5 : 1.0)

        case .sniper:
            if distance > 200 {
                moveTowardPlayer(dx: dx, dy: dy, distance: distance)
            } else if distance < 150 {
                moveAwayFromPlayer(dx: dx, dy: dy, distance: distance)
            }
            shootTimer += deltaTime
            if shootTimer >= shootInterval {
                shootTimer = 0
                shootAtPlayer(angle: atan2(dy, dx), scene: scene, speed: 400, damage: contactDamage * 3)
            }
        }
    }

    private func moveTowardPlayer(dx: CGFloat, dy: CGFloat, distance: CGFloat, speedMultiplier: CGFloat = 1.0) {
        guard distance > 0 else { return }
        let vx = (dx / distance) * moveSpeed * speedMultiplier
        let vy = (dy / distance) * moveSpeed * speedMultiplier
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)
    }

    private func moveAwayFromPlayer(dx: CGFloat, dy: CGFloat, distance: CGFloat) {
        guard distance > 0 else { return }
        let vx = -(dx / distance) * moveSpeed * 0.5
        let vy = -(dy / distance) * moveSpeed * 0.5
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)
    }

    private func shootAtPlayer(angle: CGFloat, scene: GameScene, speed: CGFloat = 250, damage: CGFloat? = nil) {
        let dmg = damage ?? contactDamage
        let proj = Projectile.enemyShot(damage: dmg, speed: speed, angle: angle)
        proj.position = self.position
        scene.addChild(proj)
        proj.launch()
    }
}
