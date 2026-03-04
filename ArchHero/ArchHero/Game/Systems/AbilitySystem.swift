import SpriteKit

enum Ability: String, CaseIterable {
    case multishot = "Multi Shot"
    case attackUp = "Attack Boost"
    case attackSpeedUp = "Attack Speed"
    case moveSpeedUp = "Speed Boost"
    case critChanceUp = "Critical Hit"
    case critDamageUp = "Critical Damage"
    case hpUp = "Max HP Up"
    case heal = "Heal"
    case pierce = "Pierce"
    case shield = "Shield"
    case lifeSteal = "Life Steal"
    case projectileSpeed = "Arrow Speed"
    case homing = "Homing Arrows"
    case diagonalArrows = "Diagonal Arrows"
    case rearArrow = "Rear Arrow"
    case bouncyWall = "Bouncy Wall"
    case dodge = "Dodge"

    var description: String {
        switch self {
        case .multishot: return "+1 front arrow"
        case .attackUp: return "+25% attack damage"
        case .attackSpeedUp: return "+20% attack speed"
        case .moveSpeedUp: return "+15% movement speed"
        case .critChanceUp: return "+8% critical chance"
        case .critDamageUp: return "+30% critical damage"
        case .hpUp: return "+20 max HP"
        case .heal: return "Restore 30% HP"
        case .pierce: return "+1 pierce through enemies"
        case .shield: return "+1 hit shield"
        case .lifeSteal: return "+3% life steal"
        case .projectileSpeed: return "+25% arrow speed"
        case .homing: return "Arrows seek enemies"
        case .diagonalArrows: return "Fire 2 diagonal arrows"
        case .rearArrow: return "Fire 1 rear arrow"
        case .bouncyWall: return "Arrows bounce off walls"
        case .dodge: return "+8% dodge chance"
        }
    }

    var iconSymbol: String {
        switch self {
        case .multishot: return ">>>"
        case .attackUp: return "ATK"
        case .attackSpeedUp: return "SPD"
        case .moveSpeedUp: return "RUN"
        case .critChanceUp: return "CRT"
        case .critDamageUp: return "CRD"
        case .hpUp: return "+HP"
        case .heal: return "HP+"
        case .pierce: return "PRC"
        case .shield: return "SLD"
        case .lifeSteal: return "VMP"
        case .projectileSpeed: return "ARW"
        case .homing: return "HMG"
        case .diagonalArrows: return "DIA"
        case .rearArrow: return "BCK"
        case .bouncyWall: return "BNC"
        case .dodge: return "DDG"
        }
    }

    var color: SKColor {
        switch self {
        case .multishot, .diagonalArrows, .rearArrow: return .systemBlue
        case .attackUp, .critChanceUp, .critDamageUp: return .systemRed
        case .attackSpeedUp, .projectileSpeed: return .systemOrange
        case .moveSpeedUp, .dodge: return .systemGreen
        case .hpUp, .heal, .lifeSteal: return .systemPink
        case .pierce, .homing, .bouncyWall: return .systemPurple
        case .shield: return .systemCyan
        }
    }

    var rarity: AbilityRarity {
        switch self {
        case .attackUp, .moveSpeedUp, .hpUp, .heal, .attackSpeedUp:
            return .common
        case .multishot, .critChanceUp, .critDamageUp, .pierce, .projectileSpeed, .dodge:
            return .rare
        case .shield, .lifeSteal, .homing, .diagonalArrows, .rearArrow, .bouncyWall:
            return .epic
        }
    }
}

enum AbilityRarity {
    case common, rare, epic

    var weight: Double {
        switch self {
        case .common: return 50
        case .rare: return 35
        case .epic: return 15
        }
    }
}

class AbilitySystem {

    static func getRandomAbilities(count: Int = 3, excluding: [Ability] = []) -> [Ability] {
        var pool: [(Ability, Double)] = []

        for ability in Ability.allCases {
            if !excluding.contains(ability) || ability == .heal || ability == .attackUp ||
               ability == .hpUp || ability == .critChanceUp {
                pool.append((ability, ability.rarity.weight))
            }
        }

        let totalWeight = pool.reduce(0) { $0 + $1.1 }
        var selected: [Ability] = []

        while selected.count < count && !pool.isEmpty {
            let roll = Double.random(in: 0..<totalWeight)
            var cumulative: Double = 0

            for (index, item) in pool.enumerated() {
                cumulative += item.1
                if roll < cumulative {
                    selected.append(item.0)
                    pool.remove(at: index)
                    break
                }
            }
        }

        // Fill remaining if needed
        while selected.count < count {
            if let random = Ability.allCases.randomElement() {
                selected.append(random)
            }
        }

        return selected
    }

    static func apply(ability: Ability, to player: Player) {
        switch ability {
        case .multishot:
            player.projectileCount += 1
        case .attackUp:
            player.attackDamage *= 1.25
        case .attackSpeedUp:
            player.attackSpeed *= 0.8  // Lower is faster
        case .moveSpeedUp:
            player.moveSpeed *= 1.15
        case .critChanceUp:
            player.critChance += 0.08
        case .critDamageUp:
            player.critMultiplier += 0.3
        case .hpUp:
            player.health.setMaxHP(player.health.maxHP + 20, healFull: false)
            player.health.heal(20)
        case .heal:
            let healAmount = player.health.maxHP * 0.3
            player.health.heal(healAmount)
        case .pierce:
            player.pierceCount += 1
        case .shield:
            player.addShield()
        case .lifeSteal:
            player.lifeSteal += 0.03
        case .projectileSpeed:
            player.projectileSpeedMultiplier *= 1.25
        case .homing:
            player.homingStrength += 2.0
        case .diagonalArrows:
            player.diagonalArrows = true
        case .rearArrow:
            player.rearArrow = true
        case .bouncyWall:
            player.bouncyWall = true
        case .dodge:
            player.dodgeChance += 0.08
        }
    }
}
