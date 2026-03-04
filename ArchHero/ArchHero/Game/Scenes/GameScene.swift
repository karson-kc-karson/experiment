import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {

    var player: Player?
    private var joystick: VirtualJoystick!
    private var hud: HUDOverlay!
    private var levelManager: LevelManager!
    private var gameLayer: SKNode!
    private var lastUpdateTime: TimeInterval = 0
    private var touchStartPos: CGPoint?
    private var activeTouchId: UITouch?
    private var isPaused: Bool = false

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.08, blue: 0.1, alpha: 1.0)
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = .zero

        setupGameLayer()
        setupArena()
        setupPlayer()
        setupHUD()
        setupJoystick()
        setupLevelManager()

        NotificationCenter.default.addObserver(self, selector: #selector(onPlayerLevelUp),
                                                name: .playerLeveledUp, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup

    private func setupGameLayer() {
        gameLayer = SKNode()
        gameLayer.name = "gameLayer"
        addChild(gameLayer)
    }

    private func setupArena() {
        // Floor
        let floor = SKSpriteNode(texture: SpriteGenerator.floorTexture(size: size))
        floor.position = CGPoint(x: size.width / 2, y: size.height / 2)
        floor.size = size
        floor.zPosition = -1
        gameLayer.addChild(floor)

        // Walls
        let wallColor = SKColor(red: 0.25, green: 0.25, blue: 0.3, alpha: 1.0)
        let t = GameConfig.wallThickness

        // Bottom wall
        let bottom = SKSpriteNode(color: wallColor, size: CGSize(width: size.width, height: t))
        bottom.position = CGPoint(x: size.width / 2, y: t / 2)
        bottom.physicsBody = SKPhysicsBody(rectangleOf: bottom.size)
        setupWallPhysics(bottom.physicsBody!)
        gameLayer.addChild(bottom)

        // Top wall
        let top = SKSpriteNode(color: wallColor, size: CGSize(width: size.width, height: t))
        top.position = CGPoint(x: size.width / 2, y: size.height - t / 2 - 80)
        top.physicsBody = SKPhysicsBody(rectangleOf: top.size)
        setupWallPhysics(top.physicsBody!)
        gameLayer.addChild(top)

        // Left wall
        let left = SKSpriteNode(color: wallColor, size: CGSize(width: t, height: size.height))
        left.position = CGPoint(x: t / 2, y: size.height / 2)
        left.physicsBody = SKPhysicsBody(rectangleOf: left.size)
        setupWallPhysics(left.physicsBody!)
        gameLayer.addChild(left)

        // Right wall
        let right = SKSpriteNode(color: wallColor, size: CGSize(width: t, height: size.height))
        right.position = CGPoint(x: size.width - t / 2, y: size.height / 2)
        right.physicsBody = SKPhysicsBody(rectangleOf: right.size)
        setupWallPhysics(right.physicsBody!)
        gameLayer.addChild(right)
    }

    private func setupWallPhysics(_ body: SKPhysicsBody) {
        body.categoryBitMask = PhysicsCategory.wall
        body.contactTestBitMask = PhysicsCategory.playerShot | PhysicsCategory.enemyShot
        body.collisionBitMask = PhysicsCategory.player | PhysicsCategory.enemy | PhysicsCategory.boss
        body.isDynamic = false
        body.friction = 0
        body.restitution = 0
    }

    private func setupPlayer() {
        let p = Player()
        p.position = CGPoint(x: size.width / 2, y: size.height * 0.25)
        gameLayer.addChild(p)
        player = p
    }

    private func setupHUD() {
        hud = HUDOverlay(sceneSize: size)
        addChild(hud)
    }

    private func setupJoystick() {
        joystick = VirtualJoystick()
        addChild(joystick)
    }

    private func setupLevelManager() {
        levelManager = LevelManager()
        levelManager.setupRoom(scene: self)
        player?.startAttacking(scene: self)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, GameManager.shared.gameState == .playing else { return }

        let location = touch.location(in: self)

        // Check HUD touches
        let hudNodes = nodes(at: location)
        for node in hudNodes {
            if node.name == "pauseButton" {
                togglePause()
                return
            }
            if node.name == "portal" {
                levelManager.playerEnteredPortal(scene: self)
                return
            }
        }

        if activeTouchId == nil {
            activeTouchId = touch
            touchStartPos = location
            joystick.show(at: location)
            player?.isMoving = true
            player?.stopAttacking()
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch === activeTouchId else { return }
        let location = touch.location(in: self)
        joystick.updateThumb(touchPosition: location)

        // Move player
        if let player = player {
            let dir = joystick.joystickDirection
            player.physicsBody?.velocity = CGVector(
                dx: dir.dx * player.moveSpeed,
                dy: dir.dy * player.moveSpeed
            )
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch === activeTouchId else { return }
        activeTouchId = nil
        joystick.hide()
        player?.isMoving = false
        player?.physicsBody?.velocity = .zero
        player?.startAttacking(scene: self)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    // MARK: - Game Loop

    override func update(_ currentTime: TimeInterval) {
        guard GameManager.shared.gameState == .playing else { return }

        let deltaTime = lastUpdateTime == 0 ? 0 : currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        guard deltaTime < 1.0 else { return } // Skip large gaps

        levelManager.update(deltaTime: deltaTime, scene: self)
        updateEnemies(deltaTime: deltaTime)
        updateProjectiles(deltaTime: deltaTime)
        updateHUD()
    }

    private func updateEnemies(deltaTime: TimeInterval) {
        guard let playerPos = player?.position else { return }

        enumerateChildNodes(withName: "enemy") { node, _ in
            if let enemy = node as? Enemy {
                enemy.update(deltaTime: deltaTime, playerPosition: playerPos, scene: self)
            }
        }

        enumerateChildNodes(withName: "boss") { node, _ in
            if let boss = node as? BossEnemy {
                boss.update(deltaTime: deltaTime, playerPosition: playerPos, scene: self)
            }
        }
    }

    private func updateProjectiles(deltaTime: TimeInterval) {
        guard let player = player else { return }

        enumerateChildNodes(withName: "playerShot") { node, _ in
            guard let proj = node as? Projectile else { return }

            // Remove out-of-bounds projectiles
            if !self.frame.contains(node.position) {
                node.removeFromParent()
                return
            }

            // Update homing
            if proj.homingStrength > 0, let target = player.findNearestEnemy(in: self) {
                proj.updateHoming(toward: target.position, deltaTime: deltaTime)
            }
        }
    }

    private func updateHUD() {
        guard let player = player else { return }
        hud.update(player: player, room: GameManager.shared.currentRoom, chapter: GameManager.shared.currentChapter)
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let nodeA = contact.bodyA.node
        let nodeB = contact.bodyB.node

        let catA = contact.bodyA.categoryBitMask
        let catB = contact.bodyB.categoryBitMask

        // Player arrow hits enemy
        if (catA == PhysicsCategory.playerShot && (catB == PhysicsCategory.enemy || catB == PhysicsCategory.boss)) {
            handlePlayerShotHit(projectile: nodeA, target: nodeB)
        } else if ((catA == PhysicsCategory.enemy || catA == PhysicsCategory.boss) && catB == PhysicsCategory.playerShot) {
            handlePlayerShotHit(projectile: nodeB, target: nodeA)
        }

        // Enemy shot hits player
        if (catA == PhysicsCategory.enemyShot && catB == PhysicsCategory.player) {
            handleEnemyShotHit(projectile: nodeA)
        } else if (catA == PhysicsCategory.player && catB == PhysicsCategory.enemyShot) {
            handleEnemyShotHit(projectile: nodeB)
        }

        // Enemy contacts player
        if (catA == PhysicsCategory.enemy && catB == PhysicsCategory.player) {
            handleEnemyContact(enemy: nodeA as? Enemy)
        } else if (catA == PhysicsCategory.player && catB == PhysicsCategory.enemy) {
            handleEnemyContact(enemy: nodeB as? Enemy)
        }

        // Boss contacts player
        if (catA == PhysicsCategory.boss && catB == PhysicsCategory.player) {
            handleBossContact(boss: nodeA as? BossEnemy)
        } else if (catA == PhysicsCategory.player && catB == PhysicsCategory.boss) {
            handleBossContact(boss: nodeB as? BossEnemy)
        }

        // Player touches pickup
        if (catA == PhysicsCategory.pickup && catB == PhysicsCategory.player) {
            handlePickup(node: nodeA)
        } else if (catA == PhysicsCategory.player && catB == PhysicsCategory.pickup) {
            handlePickup(node: nodeB)
        }

        // Projectile hits wall
        if (catA == PhysicsCategory.playerShot && catB == PhysicsCategory.wall) {
            handleWallHit(projectile: nodeA as? Projectile, wallNormal: contact.contactNormal)
        } else if (catA == PhysicsCategory.wall && catB == PhysicsCategory.playerShot) {
            handleWallHit(projectile: nodeB as? Projectile, wallNormal: CGVector(dx: -contact.contactNormal.dx, dy: -contact.contactNormal.dy))
        }

        // Enemy projectile hits wall
        if (catA == PhysicsCategory.enemyShot && catB == PhysicsCategory.wall) ||
           (catA == PhysicsCategory.wall && catB == PhysicsCategory.enemyShot) {
            let enemyProj = catA == PhysicsCategory.enemyShot ? nodeA : nodeB
            enemyProj?.removeFromParent()
        }
    }

    private func handlePlayerShotHit(projectile: SKNode?, target: SKNode?) {
        guard let proj = projectile as? Projectile, let target = target else { return }

        if !proj.canHit(enemy: target) { return }
        proj.recordHit(enemy: target)

        let isCrit = proj.damage > (player?.attackDamage ?? 0)
        DamageNumbers.show(damage: proj.damage, at: target.position, in: self, isCrit: isCrit)
        ParticleEffects.hitSpark(at: contact(between: proj, and: target), in: self)
        GameManager.shared.damageDealt += proj.damage

        // Life steal
        if let player = player, player.lifeSteal > 0 {
            let healAmount = proj.damage * player.lifeSteal
            player.health.heal(healAmount)
        }

        var killed = false

        if let enemy = target as? Enemy {
            killed = enemy.health.takeDamage(proj.damage)
            if killed {
                killEnemy(enemy)
            }
        } else if let boss = target as? BossEnemy {
            killed = boss.health.takeDamage(proj.damage)
            if killed {
                killBoss(boss)
            }
        }

        if !proj.handlePierce() {
            proj.removeFromParent()
        }
    }

    private func contact(between a: SKNode, and b: SKNode) -> CGPoint {
        return CGPoint(
            x: (a.position.x + b.position.x) / 2,
            y: (a.position.y + b.position.y) / 2
        )
    }

    private func handleEnemyShotHit(projectile: SKNode?) {
        guard let player = player else { return }

        // Dodge check
        if CGFloat.random(in: 0...1) < player.dodgeChance {
            let dodge = SKLabelNode(fontNamed: "AvenirNext-Bold")
            dodge.text = "DODGE"
            dodge.fontSize = 14
            dodge.fontColor = .systemGreen
            dodge.position = player.position
            dodge.zPosition = 500
            addChild(dodge)
            let move = SKAction.moveBy(x: 0, y: 30, duration: 0.4)
            let fade = SKAction.fadeOut(withDuration: 0.3)
            dodge.run(SKAction.sequence([SKAction.group([move, fade]), SKAction.removeFromParent()]))
            projectile?.removeFromParent()
            return
        }

        // Shield check
        if player.hitShield() {
            ParticleEffects.hitSpark(at: player.position, in: self)
            projectile?.removeFromParent()
            return
        }

        if let proj = projectile as? Projectile {
            let dead = player.health.takeDamage(proj.damage)
            GameManager.shared.damageTaken += proj.damage
            DamageNumbers.show(damage: proj.damage, at: player.position, in: self)
            ParticleEffects.screenShake(scene: self, intensity: 3)

            if dead {
                playerDied()
            }
        }
        projectile?.removeFromParent()
    }

    private func handleEnemyContact(enemy: Enemy?) {
        guard let player = player, let enemy = enemy else { return }

        if player.hitShield() {
            ParticleEffects.hitSpark(at: player.position, in: self)
            return
        }

        let dead = player.health.takeDamage(enemy.contactDamage)
        GameManager.shared.damageTaken += enemy.contactDamage
        DamageNumbers.show(damage: enemy.contactDamage, at: player.position, in: self)

        if dead { playerDied() }
    }

    private func handleBossContact(boss: BossEnemy?) {
        guard let player = player, let boss = boss else { return }

        if player.hitShield() {
            ParticleEffects.hitSpark(at: player.position, in: self)
            return
        }

        let dead = player.health.takeDamage(boss.contactDamage)
        GameManager.shared.damageTaken += boss.contactDamage
        DamageNumbers.show(damage: boss.contactDamage, at: player.position, in: self)

        if dead { playerDied() }
    }

    private func handlePickup(node: SKNode?) {
        guard let node = node, let player = player else { return }
        DropSystem.collectDrop(node: node, player: player, scene: self)
    }

    private func handleWallHit(projectile: Projectile?, wallNormal: CGVector) {
        guard let proj = projectile else { return }
        if proj.isBouncy {
            proj.bounce(normal: wallNormal)
        } else {
            proj.removeFromParent()
        }
    }

    // MARK: - Game Events

    private func killEnemy(_ enemy: Enemy) {
        GameManager.shared.enemiesKilled += 1
        ParticleEffects.deathExplosion(at: enemy.position, in: self, color: enemy.enemyType.color)
        DropSystem.spawnDrops(at: enemy.position, in: self)

        // Splitter creates smaller enemies
        if enemy.enemyType == .splitter {
            for _ in 0..<2 {
                let small = Enemy(type: .melee, chapter: GameManager.shared.currentChapter)
                small.position = CGPoint(
                    x: enemy.position.x + CGFloat.random(in: -20...20),
                    y: enemy.position.y + CGFloat.random(in: -20...20)
                )
                small.setScale(0.6)
                addChild(small)
            }
        }

        // Bomber explodes
        if enemy.enemyType == .bomber {
            ParticleEffects.deathExplosion(at: enemy.position, in: self, color: .orange)
            ParticleEffects.screenShake(scene: self, intensity: 4)
            // Damage player if close
            if let player = player {
                let dist = hypot(player.position.x - enemy.position.x, player.position.y - enemy.position.y)
                if dist < 80 {
                    let dmg = enemy.contactDamage * 2
                    let dead = player.health.takeDamage(dmg)
                    DamageNumbers.show(damage: dmg, at: player.position, in: self)
                    if dead { playerDied() }
                }
            }
        }

        enemy.removeFromParent()
    }

    private func killBoss(_ boss: BossEnemy) {
        GameManager.shared.enemiesKilled += 1
        ParticleEffects.deathExplosion(at: boss.position, in: self, color: boss.bossType.color)
        ParticleEffects.screenShake(scene: self, intensity: 8, duration: 0.4)
        DropSystem.spawnDrops(at: boss.position, in: self, isBoss: true)

        if let player = player {
            let didLevel = player.gainXP(GameConfig.xpPerBossKill)
            if didLevel {
                onPlayerLevelUp()
            }
        }

        boss.removeFromParent()
    }

    private func playerDied() {
        guard GameManager.shared.gameState == .playing else { return }
        GameManager.shared.gameState = .gameOver
        player?.stopAttacking()

        if let player = player {
            ParticleEffects.deathExplosion(at: player.position, in: self, color: .systemBlue)
            player.alpha = 0.3
        }

        // Short delay then show game over
        let wait = SKAction.wait(forDuration: 1.0)
        let showGameOver = SKAction.run { [weak self] in
            self?.showGameOver()
        }
        run(SKAction.sequence([wait, showGameOver]))
    }

    @objc private func onPlayerLevelUp() {
        guard let player = player else { return }
        GameManager.shared.gameState = .upgradeSelection
        player.stopAttacking()
        ParticleEffects.levelUpEffect(on: player, in: self)

        let wait = SKAction.wait(forDuration: 0.5)
        let show = SKAction.run { [weak self] in
            self?.showUpgradeSelection()
        }
        run(SKAction.sequence([wait, show]))
    }

    // MARK: - Scene Transitions

    func showUpgradeSelection() {
        let overlay = UpgradeSelectionScene(size: size, gameScene: self)
        overlay.zPosition = 2000
        addChild(overlay)
    }

    func applyAbility(_ ability: Ability) {
        guard let player = player else { return }
        AbilitySystem.apply(ability: ability, to: player)
        GameManager.shared.gameState = .playing
        player.startAttacking(scene: self)
    }

    func showGameOver() {
        let gameOverScene = GameOverScene(size: size)
        gameOverScene.scaleMode = .aspectFill
        view?.presentScene(gameOverScene, transition: SKTransition.fade(withDuration: 0.5))

        if let player = player {
            GameManager.shared.endRun(coins: player.coinsCollected)
        }
    }

    func showChapterComplete() {
        if let player = player {
            GameManager.shared.endRun(coins: player.coinsCollected)
        }

        let mapScene = ChapterMapScene(size: size)
        mapScene.scaleMode = .aspectFill
        view?.presentScene(mapScene, transition: SKTransition.fade(withDuration: 0.5))
    }

    func transitionToNextRoom() {
        // Fade out, reset room, fade in
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let resetRoom = SKAction.run { [weak self] in
            guard let self = self else { return }
            // Remove all enemies and projectiles
            self.enumerateChildNodes(withName: "enemy") { node, _ in node.removeFromParent() }
            self.enumerateChildNodes(withName: "boss") { node, _ in node.removeFromParent() }
            self.enumerateChildNodes(withName: "playerShot") { node, _ in node.removeFromParent() }
            self.enumerateChildNodes(withName: "enemyShot") { node, _ in node.removeFromParent() }
            self.enumerateChildNodes(withName: "portal") { node, _ in node.removeFromParent() }
            self.enumerateChildNodes(withName: "drop_*") { node, _ in node.removeFromParent() }

            // Reset player position
            self.player?.position = CGPoint(x: self.size.width / 2, y: self.size.height * 0.25)
            self.player?.physicsBody?.velocity = .zero

            // Start new room
            self.levelManager.setupRoom(scene: self)
            GameManager.shared.gameState = .playing
        }
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)

        gameLayer.run(SKAction.sequence([fadeOut, resetRoom, fadeIn]))
        player?.startAttacking(scene: self)
    }

    func revivePlayer() {
        guard let player = player else { return }
        player.health.heal(GameConfig.reviveAdRewardHP)
        player.alpha = 1.0
        GameManager.shared.gameState = .playing
        GameManager.shared.useRevive()
        player.startAttacking(scene: self)

        // Brief invincibility
        player.physicsBody?.categoryBitMask = PhysicsCategory.none
        let invincible = SKAction.sequence([
            SKAction.wait(forDuration: 2.0),
            SKAction.run {
                player.physicsBody?.categoryBitMask = PhysicsCategory.player
            }
        ])
        let blink = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.15),
            SKAction.fadeAlpha(to: 1.0, duration: 0.15)
        ])
        player.run(invincible)
        player.run(SKAction.repeat(blink, count: 7), withKey: "invincible_blink")
    }

    private func togglePause() {
        isPaused = !isPaused
        self.scene?.isPaused = isPaused
        GameManager.shared.gameState = isPaused ? .paused : .playing
    }

    // Override addChild to add to gameLayer for proper shaking
    func addChildToGame(_ node: SKNode) {
        gameLayer.addChild(node)
    }

    override func addChild(_ node: SKNode) {
        if node.zPosition >= 900 || node is VirtualJoystick || node.name == "hud" {
            super.addChild(node)
        } else {
            gameLayer?.addChild(node) ?? super.addChild(node)
        }
    }
}
