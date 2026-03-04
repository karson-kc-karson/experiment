import SpriteKit

class Projectile: SKSpriteNode {

    var damage: CGFloat
    var speed: CGFloat
    var angle: CGFloat
    var pierceRemaining: Int
    var homingStrength: CGFloat
    var isPlayerProjectile: Bool
    var isBouncy: Bool
    var bounceCount: Int = 0
    private var hitEnemies: Set<String> = []

    private init(damage: CGFloat, speed: CGFloat, angle: CGFloat, isPlayer: Bool,
                 pierce: Int = 0, homing: CGFloat = 0, bouncy: Bool = false) {
        self.damage = damage
        self.speed = speed
        self.angle = angle
        self.isPlayerProjectile = isPlayer
        self.pierceRemaining = pierce
        self.homingStrength = homing
        self.isBouncy = bouncy

        let size = isPlayer ? GameConfig.arrowSize : CGSize(width: 10, height: 10)
        let texture = SpriteGenerator.projectileTexture(isPlayer: isPlayer, size: size)
        super.init(texture: texture, color: .clear, size: size)

        self.zPosition = 80
        self.zRotation = angle - .pi / 2
        self.name = isPlayer ? "playerShot" : "enemyShot"

        setupPhysics(isPlayer: isPlayer, size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func playerArrow(damage: CGFloat, speed: CGFloat, angle: CGFloat,
                             pierce: Int = 0, homing: CGFloat = 0, bouncy: Bool = false) -> Projectile {
        return Projectile(damage: damage, speed: speed, angle: angle, isPlayer: true,
                          pierce: pierce, homing: homing, bouncy: bouncy)
    }

    static func enemyShot(damage: CGFloat, speed: CGFloat, angle: CGFloat) -> Projectile {
        return Projectile(damage: damage, speed: speed, angle: angle, isPlayer: false)
    }

    private func setupPhysics(isPlayer: Bool, size: CGSize) {
        let body = SKPhysicsBody(rectangleOf: size)
        body.categoryBitMask = isPlayer ? PhysicsCategory.playerShot : PhysicsCategory.enemyShot
        body.contactTestBitMask = isPlayer ? (PhysicsCategory.enemy | PhysicsCategory.boss | PhysicsCategory.wall) : (PhysicsCategory.player | PhysicsCategory.wall)
        body.collisionBitMask = PhysicsCategory.none
        body.isDynamic = true
        body.affectedByGravity = false
        body.allowsRotation = false
        body.friction = 0
        body.linearDamping = 0
        body.restitution = 0
        self.physicsBody = body
    }

    func launch() {
        let vx = cos(angle) * speed
        let vy = sin(angle) * speed
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)

        // Auto-remove after 4 seconds
        let expire = SKAction.sequence([
            SKAction.wait(forDuration: 4.0),
            SKAction.removeFromParent()
        ])
        run(expire, withKey: "expire")
    }

    func canHit(enemy: SKNode) -> Bool {
        guard let name = enemy.name else { return true }
        let id = "\(name)_\(ObjectIdentifier(enemy).hashValue)"
        return !hitEnemies.contains(id)
    }

    func recordHit(enemy: SKNode) {
        guard let name = enemy.name else { return }
        let id = "\(name)_\(ObjectIdentifier(enemy).hashValue)"
        hitEnemies.insert(id)
    }

    func handlePierce() -> Bool {
        if pierceRemaining > 0 {
            pierceRemaining -= 1
            return true // Continue flying
        }
        return false // Should be removed
    }

    func bounce(normal: CGVector) {
        guard isBouncy, bounceCount < 3 else {
            removeFromParent()
            return
        }
        bounceCount += 1

        // Reflect velocity
        let vel = physicsBody?.velocity ?? CGVector(dx: 0, dy: 0)
        let dot = vel.dx * normal.dx + vel.dy * normal.dy
        let reflected = CGVector(
            dx: vel.dx - 2 * dot * normal.dx,
            dy: vel.dy - 2 * dot * normal.dy
        )
        physicsBody?.velocity = reflected
        angle = atan2(reflected.dy, reflected.dx)
        zRotation = angle - .pi / 2
    }

    func updateHoming(toward target: CGPoint, deltaTime: TimeInterval) {
        guard homingStrength > 0 else { return }

        let dx = target.x - position.x
        let dy = target.y - position.y
        let targetAngle = atan2(dy, dx)

        var angleDiff = targetAngle - angle
        while angleDiff > .pi { angleDiff -= 2 * .pi }
        while angleDiff < -.pi { angleDiff += 2 * .pi }

        let maxTurn = homingStrength * CGFloat(deltaTime)
        let turn = max(-maxTurn, min(maxTurn, angleDiff))
        angle += turn

        let vx = cos(angle) * speed
        let vy = sin(angle) * speed
        physicsBody?.velocity = CGVector(dx: vx, dy: vy)
        zRotation = angle - .pi / 2
    }
}
