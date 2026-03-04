import Foundation

class PersistenceManager {

    static let shared = PersistenceManager()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let totalCoins = "totalCoins"
        static let highestChapter = "highestChapter"
        static let highestRoom = "highestRoom"
        static let gamesPlayed = "gamesPlayed"
        static let totalEnemiesKilled = "totalEnemiesKilled"
        static let isMuted = "isMuted"
        static let adsRemoved = "adsRemoved"
        static let purchasedItems = "purchasedItems"
    }

    // Currency
    var totalCoins: Int = 0

    // Progress
    var highestChapter: Int = 1
    var highestRoom: Int = 1
    var gamesPlayed: Int = 0
    var totalEnemiesKilled: Int = 0

    // Settings
    var isMuted: Bool = false
    var adsRemoved: Bool = false

    // Purchases
    var purchasedItems: [String] = []

    private init() {}

    func loadData() {
        totalCoins = defaults.integer(forKey: Keys.totalCoins)
        highestChapter = max(1, defaults.integer(forKey: Keys.highestChapter))
        highestRoom = max(1, defaults.integer(forKey: Keys.highestRoom))
        gamesPlayed = defaults.integer(forKey: Keys.gamesPlayed)
        totalEnemiesKilled = defaults.integer(forKey: Keys.totalEnemiesKilled)
        isMuted = defaults.bool(forKey: Keys.isMuted)
        adsRemoved = defaults.bool(forKey: Keys.adsRemoved)
        purchasedItems = defaults.stringArray(forKey: Keys.purchasedItems) ?? []

        AudioManager.shared.muted = isMuted
    }

    func saveData() {
        defaults.set(totalCoins, forKey: Keys.totalCoins)
        defaults.set(highestChapter, forKey: Keys.highestChapter)
        defaults.set(highestRoom, forKey: Keys.highestRoom)
        defaults.set(gamesPlayed, forKey: Keys.gamesPlayed)
        defaults.set(totalEnemiesKilled, forKey: Keys.totalEnemiesKilled)
        defaults.set(isMuted, forKey: Keys.isMuted)
        defaults.set(adsRemoved, forKey: Keys.adsRemoved)
        defaults.set(purchasedItems, forKey: Keys.purchasedItems)
    }

    func addCoins(_ amount: Int) {
        totalCoins += amount
    }

    func spendCoins(_ amount: Int) -> Bool {
        guard totalCoins >= amount else { return false }
        totalCoins -= amount
        return true
    }

    func updateHighScore(chapter: Int, room: Int) {
        if chapter > highestChapter || (chapter == highestChapter && room > highestRoom) {
            highestChapter = chapter
            highestRoom = room
        }
    }

    func recordGamePlayed() {
        gamesPlayed += 1
    }

    func addKills(_ count: Int) {
        totalEnemiesKilled += count
    }

    func hasPurchased(_ itemID: String) -> Bool {
        return purchasedItems.contains(itemID)
    }

    func recordPurchase(_ itemID: String) {
        if !purchasedItems.contains(itemID) {
            purchasedItems.append(itemID)
        }
    }
}
