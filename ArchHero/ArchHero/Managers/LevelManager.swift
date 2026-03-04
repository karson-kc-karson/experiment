import SpriteKit

class LevelManager {

    private let waveManager = EnemyWaveManager()
    private var roomCleared: Bool = false
    private var portalSpawned: Bool = false

    var isRoomCleared: Bool { roomCleared }

    func setupRoom(scene: GameScene) {
        roomCleared = false
        portalSpawned = false

        if GameManager.shared.isBossRoom() {
            let bossType = BossType.allCases[GameManager.shared.currentChapter % BossType.allCases.count]
            waveManager.spawnBoss(type: bossType, chapter: GameManager.shared.currentChapter, in: scene)
        } else {
            waveManager.startWave(room: GameManager.shared.currentRoom, chapter: GameManager.shared.currentChapter)
        }
    }

    func update(deltaTime: TimeInterval, scene: GameScene) {
        if !roomCleared {
            waveManager.update(deltaTime: deltaTime, scene: scene)
            checkRoomCleared(scene: scene)
        }
    }

    private func checkRoomCleared(scene: GameScene) {
        var enemyCount = 0
        scene.enumerateChildNodes(withName: "enemy") { _, _ in enemyCount += 1 }
        scene.enumerateChildNodes(withName: "boss") { _, _ in enemyCount += 1 }

        if enemyCount == 0 && waveManager.allEnemiesSpawned {
            roomCleared = true
            onRoomCleared(scene: scene)
        }
    }

    private func onRoomCleared(scene: GameScene) {
        guard !portalSpawned else { return }
        portalSpawned = true

        // Short delay before showing portal
        let wait = SKAction.wait(forDuration: 0.8)
        let showPortal = SKAction.run { [weak scene] in
            guard let scene = scene else { return }
            ParticleEffects.portalEffect(
                at: CGPoint(x: scene.size.width / 2, y: scene.size.height * 0.6),
                in: scene
            )
        }
        scene.run(SKAction.sequence([wait, showPortal]))

        // Show "Room Clear!" text
        let clearLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        clearLabel.text = GameManager.shared.isBossRoom() ? "BOSS DEFEATED!" : "ROOM CLEAR!"
        clearLabel.fontSize = 28
        clearLabel.fontColor = .systemYellow
        clearLabel.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        clearLabel.zPosition = 800
        clearLabel.setScale(0)
        scene.addChild(clearLabel)

        let appear = SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 1.2, duration: 0.3),
                SKAction.fadeIn(withDuration: 0.3)
            ]),
            SKAction.wait(forDuration: 1.0),
            SKAction.group([
                SKAction.fadeOut(withDuration: 0.5),
                SKAction.moveBy(x: 0, y: 30, duration: 0.5)
            ]),
            SKAction.removeFromParent()
        ])
        clearLabel.run(appear)
    }

    func playerEnteredPortal(scene: GameScene) {
        guard roomCleared else { return }

        // Remove portal
        scene.childNode(withName: "portal")?.removeFromParent()

        let chapterComplete = GameManager.shared.advanceRoom()
        if chapterComplete {
            // Chapter complete - show victory or advance
            GameManager.shared.gameState = .victory
            scene.showChapterComplete()
        } else {
            // Transition to next room
            GameManager.shared.gameState = .roomTransition
            scene.transitionToNextRoom()
        }
    }
}
