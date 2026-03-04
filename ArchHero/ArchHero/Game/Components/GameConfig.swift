import CoreGraphics
import SpriteKit

struct GameConfig {
    // Screen
    static let designWidth: CGFloat = 390
    static let designHeight: CGFloat = 844

    // Player
    static let playerSpeed: CGFloat = 200
    static let playerBaseHP: CGFloat = 100
    static let playerBaseAttack: CGFloat = 15
    static let playerAttackSpeed: TimeInterval = 0.8
    static let playerSize: CGFloat = 40
    static let playerColor: SKColor = .systemBlue

    // Projectile
    static let arrowSpeed: CGFloat = 500
    static let arrowSize: CGSize = CGSize(width: 8, height: 20)

    // Enemies
    static let enemyBaseHP: CGFloat = 30
    static let enemyBaseDamage: CGFloat = 10
    static let enemySpeed: CGFloat = 80
    static let enemySize: CGFloat = 35

    // Boss
    static let bossHPMultiplier: CGFloat = 8.0
    static let bossSizeMultiplier: CGFloat = 2.0
    static let bossDamageMultiplier: CGFloat = 2.0

    // Level
    static let roomsPerChapter: Int = 10
    static let bossRoom: Int = 10
    static let maxChapters: Int = 20
    static let hpScalePerChapter: CGFloat = 1.3
    static let damageScalePerChapter: CGFloat = 1.2

    // Arena
    static let arenaMargin: CGFloat = 20
    static let wallThickness: CGFloat = 10

    // Experience / Leveling
    static let xpPerKill: Int = 10
    static let xpPerBossKill: Int = 50
    static let baseXPToLevel: Int = 50
    static let xpLevelScale: Double = 1.4

    // Coins
    static let coinsPerKill: Int = 1
    static let coinsPerBossKill: Int = 10

    // Drop Rates
    static let healthDropChance: Double = 0.15
    static let healthDropAmount: CGFloat = 20

    // Monetization
    static let reviveAdRewardHP: CGFloat = 50
    static let maxFreeRevivesPerRun: Int = 1
}
