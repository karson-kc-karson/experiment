import SpriteKit

class HUDOverlay: SKNode {

    private var healthBar: SKShapeNode!
    private var healthFill: SKShapeNode!
    private var healthLabel: SKLabelNode!
    private var xpBar: SKShapeNode!
    private var xpFill: SKShapeNode!
    private var levelLabel: SKLabelNode!
    private var coinLabel: SKLabelNode!
    private var roomLabel: SKLabelNode!
    private var chapterLabel: SKLabelNode!
    private var pauseButton: SKShapeNode!

    private let barWidth: CGFloat
    private let barHeight: CGFloat = 12
    private let margin: CGFloat = 16

    init(sceneSize: CGSize) {
        self.barWidth = sceneSize.width - 80
        super.init()
        self.zPosition = 900
        self.name = "hud"
        setupHUD(sceneSize: sceneSize)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupHUD(sceneSize: CGSize) {
        let topY = sceneSize.height - 50

        // Health bar background
        healthBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 6)
        healthBar.fillColor = SKColor(white: 0.2, alpha: 0.8)
        healthBar.strokeColor = .gray
        healthBar.lineWidth = 1
        healthBar.position = CGPoint(x: sceneSize.width / 2, y: topY)
        addChild(healthBar)

        // Health fill
        healthFill = SKShapeNode(rectOf: CGSize(width: barWidth - 4, height: barHeight - 4), cornerRadius: 4)
        healthFill.fillColor = .systemRed
        healthFill.strokeColor = .clear
        addChild(healthFill)
        healthFill.position = healthBar.position

        // Health text
        healthLabel = createLabel(fontSize: 10)
        healthLabel.position = CGPoint(x: sceneSize.width / 2, y: topY - 3)
        healthLabel.zPosition = 910
        addChild(healthLabel)

        // XP bar
        let xpY = topY - 18
        xpBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: 6), cornerRadius: 3)
        xpBar.fillColor = SKColor(white: 0.2, alpha: 0.8)
        xpBar.strokeColor = .darkGray
        xpBar.lineWidth = 0.5
        xpBar.position = CGPoint(x: sceneSize.width / 2, y: xpY)
        addChild(xpBar)

        xpFill = SKShapeNode(rectOf: CGSize(width: 1, height: 4), cornerRadius: 2)
        xpFill.fillColor = .systemCyan
        xpFill.strokeColor = .clear
        xpFill.position = CGPoint(x: margin + 2, y: xpY)
        addChild(xpFill)

        // Level label
        levelLabel = createLabel(fontSize: 12)
        levelLabel.position = CGPoint(x: margin + 10, y: topY + 8)
        levelLabel.horizontalAlignmentMode = .left
        levelLabel.text = "Lv.1"
        addChild(levelLabel)

        // Room/Chapter label
        chapterLabel = createLabel(fontSize: 11)
        chapterLabel.position = CGPoint(x: sceneSize.width / 2, y: topY + 10)
        chapterLabel.horizontalAlignmentMode = .center
        addChild(chapterLabel)

        roomLabel = createLabel(fontSize: 14)
        roomLabel.position = CGPoint(x: sceneSize.width / 2, y: topY + 24)
        roomLabel.horizontalAlignmentMode = .center
        addChild(roomLabel)

        // Coin display
        let coinIcon = SKShapeNode(circleOfRadius: 7)
        coinIcon.fillColor = .systemYellow
        coinIcon.strokeColor = .orange
        coinIcon.lineWidth = 1
        coinIcon.position = CGPoint(x: sceneSize.width - margin - 50, y: topY + 12)
        addChild(coinIcon)

        coinLabel = createLabel(fontSize: 13)
        coinLabel.position = CGPoint(x: sceneSize.width - margin - 38, y: topY + 8)
        coinLabel.horizontalAlignmentMode = .left
        coinLabel.text = "0"
        addChild(coinLabel)

        // Pause button
        pauseButton = SKShapeNode(rectOf: CGSize(width: 36, height: 36), cornerRadius: 8)
        pauseButton.fillColor = SKColor(white: 0.2, alpha: 0.7)
        pauseButton.strokeColor = .gray
        pauseButton.lineWidth = 1
        pauseButton.position = CGPoint(x: sceneSize.width - margin - 18, y: topY - 40)
        pauseButton.name = "pauseButton"
        addChild(pauseButton)

        let pauseIcon = SKLabelNode(text: "⏸")
        pauseIcon.fontSize = 18
        pauseIcon.verticalAlignmentMode = .center
        pauseIcon.name = "pauseButton"
        pauseButton.addChild(pauseIcon)
    }

    private func createLabel(fontSize: CGFloat) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = fontSize
        label.fontColor = .white
        label.zPosition = 905
        label.verticalAlignmentMode = .center
        return label
    }

    func update(player: Player, room: Int, chapter: Int) {
        // Health
        let hpPercent = player.health.healthPercent
        let newWidth = max(1, (barWidth - 4) * hpPercent)
        let offset = -(barWidth - 4 - newWidth) / 2

        healthFill.removeFromParent()
        healthFill = SKShapeNode(rectOf: CGSize(width: newWidth, height: barHeight - 4), cornerRadius: 4)
        healthFill.fillColor = hpPercent > 0.5 ? .systemGreen : (hpPercent > 0.25 ? .systemYellow : .systemRed)
        healthFill.strokeColor = .clear
        healthFill.position = CGPoint(x: healthBar.position.x + offset, y: healthBar.position.y)
        healthFill.zPosition = 901
        addChild(healthFill)

        healthLabel.text = "\(Int(player.health.currentHP))/\(Int(player.health.maxHP))"

        // XP
        let xpPercent = CGFloat(player.currentXP) / CGFloat(max(1, player.xpToNextLevel))
        let xpWidth = max(1, (barWidth - 4) * xpPercent)
        let xpOffset = -(barWidth - 4 - xpWidth) / 2

        xpFill.removeFromParent()
        xpFill = SKShapeNode(rectOf: CGSize(width: xpWidth, height: 4), cornerRadius: 2)
        xpFill.fillColor = .systemCyan
        xpFill.strokeColor = .clear
        xpFill.position = CGPoint(x: xpBar.position.x + xpOffset, y: xpBar.position.y)
        xpFill.zPosition = 901
        addChild(xpFill)

        // Labels
        levelLabel.text = "Lv.\(player.level)"
        coinLabel.text = "\(player.coinsCollected)"
        chapterLabel.text = "Chapter \(chapter)"
        roomLabel.text = "Room \(room)/\(GameConfig.roomsPerChapter)"
    }
}
