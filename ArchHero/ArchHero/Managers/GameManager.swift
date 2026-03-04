import SpriteKit

enum GameState {
    case playing
    case paused
    case upgradeSelection
    case roomTransition
    case gameOver
    case victory
}

class GameManager {

    static let shared = GameManager()

    var currentChapter: Int = 1
    var currentRoom: Int = 1
    var gameState: GameState = .playing
    var totalCoinsEarned: Int = 0
    var highestChapter: Int = 1
    var highestRoom: Int = 1
    var freeRevivesUsed: Int = 0

    // Stats for current run
    var enemiesKilled: Int = 0
    var damageDealt: CGFloat = 0
    var damageTaken: CGFloat = 0

    private init() {}

    func startNewRun() {
        currentRoom = 1
        gameState = .playing
        freeRevivesUsed = 0
        enemiesKilled = 0
        damageDealt = 0
        damageTaken = 0
    }

    func advanceRoom() -> Bool {
        currentRoom += 1

        // Track progress
        if currentChapter > highestChapter ||
            (currentChapter == highestChapter && currentRoom > highestRoom) {
            highestChapter = currentChapter
            highestRoom = currentRoom
        }

        if currentRoom > GameConfig.roomsPerChapter {
            // Chapter complete!
            return true
        }
        return false
    }

    func advanceChapter() {
        currentChapter += 1
        currentRoom = 1
        if currentChapter > highestChapter {
            highestChapter = currentChapter
        }
    }

    func canRevive() -> Bool {
        return freeRevivesUsed < GameConfig.maxFreeRevivesPerRun
    }

    func useRevive() {
        freeRevivesUsed += 1
    }

    func endRun(coins: Int) {
        totalCoinsEarned += coins
        PersistenceManager.shared.addCoins(coins)
        PersistenceManager.shared.updateHighScore(chapter: highestChapter, room: highestRoom)
        PersistenceManager.shared.saveData()
    }

    func isBossRoom() -> Bool {
        return currentRoom == GameConfig.bossRoom
    }
}
