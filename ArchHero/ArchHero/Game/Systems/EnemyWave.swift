import SpriteKit

struct WaveDefinition {
    let enemies: [(type: EnemyType, count: Int)]
    let spawnDelay: TimeInterval

    static func forRoom(_ room: Int, chapter: Int) -> WaveDefinition {
        let isBossRoom = room == GameConfig.bossRoom
        if isBossRoom {
            return WaveDefinition(enemies: [], spawnDelay: 0)
        }

        let baseCount = 2 + room / 2
        let maxTypes = min(room / 2 + 1, EnemyType.allCases.count)

        var enemies: [(EnemyType, Int)] = []
        let availableTypes = Array(EnemyType.allCases.prefix(maxTypes))

        var remaining = baseCount
        for (index, type) in availableTypes.enumerated() {
            if index == availableTypes.count - 1 {
                enemies.append((type, remaining))
            } else {
                let count = max(1, remaining / (availableTypes.count - index))
                enemies.append((type, count))
                remaining -= count
            }
        }

        let delay = max(0.3, 1.0 - Double(chapter) * 0.05)
        return WaveDefinition(enemies: enemies, spawnDelay: delay)
    }
}

class EnemyWaveManager {

    private var currentWave: WaveDefinition?
    private var spawnQueue: [(type: EnemyType, chapter: Int)] = []
    private var spawnTimer: TimeInterval = 0
    private var isSpawning: Bool = false
    var allEnemiesSpawned: Bool { spawnQueue.isEmpty && !isSpawning }

    func startWave(room: Int, chapter: Int) {
        let wave = WaveDefinition.forRoom(room, chapter: chapter)
        currentWave = wave
        spawnQueue.removeAll()

        for (type, count) in wave.enemies {
            for _ in 0..<count {
                spawnQueue.append((type: type, chapter: chapter))
            }
        }
        spawnQueue.shuffle()
        spawnTimer = 0
        isSpawning = true
    }

    func update(deltaTime: TimeInterval, scene: GameScene) {
        guard isSpawning, !spawnQueue.isEmpty, let wave = currentWave else {
            isSpawning = false
            return
        }

        spawnTimer += deltaTime
        if spawnTimer >= wave.spawnDelay {
            spawnTimer = 0
            let spawnInfo = spawnQueue.removeFirst()
            spawnEnemy(type: spawnInfo.type, chapter: spawnInfo.chapter, in: scene)
        }
    }

    private func spawnEnemy(type: EnemyType, chapter: Int, in scene: GameScene) {
        let enemy = Enemy(type: type, chapter: chapter)
        let spawnPos = randomSpawnPosition(in: scene, awayFrom: scene.player?.position ?? CGPoint(x: scene.size.width / 2, y: scene.size.height / 2))
        enemy.position = spawnPos
        scene.addChild(enemy)

        // Spawn animation
        enemy.setScale(0)
        enemy.alpha = 0
        let appear = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.3),
            SKAction.fadeIn(withDuration: 0.3)
        ])
        enemy.run(appear)
    }

    func spawnBoss(type: BossType, chapter: Int, in scene: GameScene) {
        let boss = BossEnemy(type: type, chapter: chapter)
        boss.position = CGPoint(x: scene.size.width / 2, y: scene.size.height * 0.7)
        scene.addChild(boss)

        boss.setScale(0)
        boss.alpha = 0
        let appear = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.5),
            SKAction.fadeIn(withDuration: 0.5)
        ])
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -5, y: 0, duration: 0.05),
            SKAction.moveBy(x: 10, y: 0, duration: 0.05),
            SKAction.moveBy(x: -5, y: 0, duration: 0.05)
        ])
        boss.run(SKAction.sequence([appear, SKAction.repeat(shake, count: 3)]))
    }

    private func randomSpawnPosition(in scene: SKScene, awayFrom playerPos: CGPoint) -> CGPoint {
        let margin: CGFloat = 50
        var pos: CGPoint
        repeat {
            let edge = Int.random(in: 0...3)
            switch edge {
            case 0: // Top
                pos = CGPoint(x: CGFloat.random(in: margin...(scene.size.width - margin)), y: scene.size.height - margin)
            case 1: // Right
                pos = CGPoint(x: scene.size.width - margin, y: CGFloat.random(in: margin...(scene.size.height - margin)))
            case 2: // Bottom
                pos = CGPoint(x: CGFloat.random(in: margin...(scene.size.width - margin)), y: margin)
            default: // Left
                pos = CGPoint(x: margin, y: CGFloat.random(in: margin...(scene.size.height - margin)))
            }
        } while hypot(pos.x - playerPos.x, pos.y - playerPos.y) < 100

        return pos
    }
}
