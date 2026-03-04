import Foundation

struct PhysicsCategory {
    static let none:        UInt32 = 0
    static let player:      UInt32 = 0b1        // 1
    static let enemy:       UInt32 = 0b10       // 2
    static let playerShot:  UInt32 = 0b100      // 4
    static let enemyShot:   UInt32 = 0b1000     // 8
    static let wall:        UInt32 = 0b10000    // 16
    static let pickup:      UInt32 = 0b100000   // 32
    static let boss:        UInt32 = 0b1000000  // 64
}
