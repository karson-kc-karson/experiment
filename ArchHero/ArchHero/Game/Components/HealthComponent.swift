import SpriteKit

class HealthComponent {
    var maxHP: CGFloat
    var currentHP: CGFloat
    private weak var ownerNode: SKNode?
    private var healthBar: SKShapeNode?
    private var healthFill: SKShapeNode?
    private let barWidth: CGFloat
    private let barHeight: CGFloat = 4

    var isAlive: Bool { currentHP > 0 }
    var healthPercent: CGFloat { max(0, currentHP / maxHP) }

    init(maxHP: CGFloat, owner: SKNode, barWidth: CGFloat = 30) {
        self.maxHP = maxHP
        self.currentHP = maxHP
        self.ownerNode = owner
        self.barWidth = barWidth
        setupHealthBar()
    }

    private func setupHealthBar() {
        guard let owner = ownerNode else { return }

        let bgBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        bgBar.fillColor = .darkGray
        bgBar.strokeColor = .black
        bgBar.lineWidth = 0.5
        bgBar.position = CGPoint(x: 0, y: owner.frame.height / 2 + 8)
        bgBar.zPosition = 10
        bgBar.name = "healthBarBg"
        owner.addChild(bgBar)
        healthBar = bgBar

        let fill = SKShapeNode(rectOf: CGSize(width: barWidth - 2, height: barHeight - 2), cornerRadius: 1)
        fill.fillColor = .systemGreen
        fill.strokeColor = .clear
        fill.position = .zero
        fill.zPosition = 11
        fill.name = "healthBarFill"
        bgBar.addChild(fill)
        healthFill = fill
    }

    func takeDamage(_ amount: CGFloat) -> Bool {
        currentHP = max(0, currentHP - amount)
        updateHealthBar()

        if let owner = ownerNode {
            let flash = SKAction.sequence([
                SKAction.colorize(with: .red, colorBlendFactor: 0.8, duration: 0.05),
                SKAction.colorize(withColorBlendFactor: 0.0, duration: 0.1)
            ])
            owner.run(flash)
        }

        return currentHP <= 0
    }

    func heal(_ amount: CGFloat) {
        currentHP = min(maxHP, currentHP + amount)
        updateHealthBar()
    }

    func setMaxHP(_ newMax: CGFloat, healFull: Bool = false) {
        maxHP = newMax
        if healFull {
            currentHP = maxHP
        }
        updateHealthBar()
    }

    private func updateHealthBar() {
        guard let fill = healthFill else { return }
        let percent = healthPercent
        let newWidth = (barWidth - 2) * percent
        let rect = CGSize(width: max(0.1, newWidth), height: barHeight - 2)
        let newFill = SKShapeNode(rectOf: rect, cornerRadius: 1)
        newFill.fillColor = percent > 0.5 ? .systemGreen : (percent > 0.25 ? .systemYellow : .systemRed)
        newFill.strokeColor = .clear
        newFill.position = CGPoint(x: -(barWidth - 2 - newWidth) / 2, y: 0)
        newFill.zPosition = fill.zPosition
        newFill.name = fill.name

        if let parent = fill.parent {
            fill.removeFromParent()
            parent.addChild(newFill)
            healthFill = newFill
        }
    }

    func hideBar() {
        healthBar?.isHidden = true
    }

    func showBar() {
        healthBar?.isHidden = false
    }
}
