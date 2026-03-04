import SpriteKit

class GameOverScene: SKScene {

    private var canRevive: Bool = false

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.08, green: 0.02, blue: 0.02, alpha: 1.0)
        canRevive = GameManager.shared.canRevive()
        setupUI()
    }

    private func setupUI() {
        // Dark overlay
        let overlay = SKShapeNode(rectOf: size)
        overlay.fillColor = SKColor.black.withAlphaComponent(0.6)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = 0
        addChild(overlay)

        // Game Over title
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "GAME OVER"
        title.fontSize = 42
        title.fontColor = .systemRed
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.7)
        title.zPosition = 10
        addChild(title)

        // Stats
        let manager = GameManager.shared
        let stats: [(String, String)] = [
            ("Chapter", "\(manager.currentChapter)"),
            ("Room", "\(manager.currentRoom)/\(GameConfig.roomsPerChapter)"),
            ("Enemies Killed", "\(manager.enemiesKilled)"),
            ("Damage Dealt", "\(Int(manager.damageDealt))"),
            ("Damage Taken", "\(Int(manager.damageTaken))"),
        ]

        var y = size.height * 0.58
        for (label, value) in stats {
            let row = createStatRow(label: label, value: value, y: y)
            addChild(row)
            y -= 28
        }

        // Coins earned
        let coinLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        coinLabel.text = "+\(manager.totalCoinsEarned) coins earned"
        coinLabel.fontSize = 18
        coinLabel.fontColor = .systemYellow
        coinLabel.position = CGPoint(x: size.width / 2, y: y - 10)
        coinLabel.zPosition = 10
        addChild(coinLabel)

        // Revive button (watch ad)
        if canRevive {
            let reviveButton = createButton(
                text: "REVIVE (Watch Ad)",
                position: CGPoint(x: size.width / 2, y: size.height * 0.25),
                color: .systemPurple,
                name: "reviveButton"
            )
            addChild(reviveButton)
        }

        // Retry button
        let retryButton = createButton(
            text: "RETRY",
            position: CGPoint(x: size.width / 2, y: canRevive ? size.height * 0.16 : size.height * 0.22),
            color: .systemGreen,
            name: "retryButton"
        )
        addChild(retryButton)

        // Main menu button
        let menuButton = createButton(
            text: "MAIN MENU",
            position: CGPoint(x: size.width / 2, y: canRevive ? size.height * 0.07 : size.height * 0.13),
            color: .systemGray,
            name: "menuButton"
        )
        addChild(menuButton)
    }

    private func createStatRow(label: String, value: String, y: CGFloat) -> SKNode {
        let container = SKNode()
        container.zPosition = 10

        let labelNode = SKLabelNode(fontNamed: "AvenirNext-Medium")
        labelNode.text = label
        labelNode.fontSize = 15
        labelNode.fontColor = .lightGray
        labelNode.position = CGPoint(x: size.width * 0.3, y: y)
        labelNode.horizontalAlignmentMode = .left
        container.addChild(labelNode)

        let valueNode = SKLabelNode(fontNamed: "AvenirNext-Bold")
        valueNode.text = value
        valueNode.fontSize = 15
        valueNode.fontColor = .white
        valueNode.position = CGPoint(x: size.width * 0.75, y: y)
        valueNode.horizontalAlignmentMode = .right
        container.addChild(valueNode)

        return container
    }

    private func createButton(text: String, position: CGPoint, color: SKColor, name: String) -> SKNode {
        let container = SKNode()
        container.position = position
        container.name = name

        let bg = SKShapeNode(rectOf: CGSize(width: 260, height: 48), cornerRadius: 10)
        bg.fillColor = color
        bg.strokeColor = color.withAlphaComponent(0.5)
        bg.lineWidth = 2
        bg.name = name
        container.addChild(bg)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = 18
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.name = name
        container.addChild(label)

        return container
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            if node.name == "reviveButton" {
                // In production, show rewarded ad here via AdManager
                // For now, revive directly
                revivePlayer()
                return
            }
            if node.name == "retryButton" {
                retryGame()
                return
            }
            if node.name == "menuButton" {
                goToMainMenu()
                return
            }
        }
    }

    private func revivePlayer() {
        // Would show ad via AdManager.shared.showRewardedAd
        // On success:
        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: SKTransition.fade(withDuration: 0.3))
        // The game scene needs to revive the player - simplified here
    }

    private func retryGame() {
        GameManager.shared.startNewRun()
        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: SKTransition.fade(withDuration: 0.5))
    }

    private func goToMainMenu() {
        let menuScene = MainMenuScene(size: size)
        menuScene.scaleMode = .aspectFill
        view?.presentScene(menuScene, transition: SKTransition.fade(withDuration: 0.5))
    }
}
