import SpriteKit

class ChapterMapScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.06, green: 0.06, blue: 0.1, alpha: 1.0)
        setupUI()
    }

    private func setupUI() {
        // Title
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "CHAPTERS"
        title.fontSize = 32
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height - 80)
        title.zPosition = 10
        addChild(title)

        // Back button
        let backButton = SKLabelNode(fontNamed: "AvenirNext-Bold")
        backButton.text = "< Back"
        backButton.fontSize = 18
        backButton.fontColor = .systemBlue
        backButton.position = CGPoint(x: 60, y: size.height - 80)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)

        // Chapter grid
        let columns = 3
        let cellSize: CGFloat = 90
        let spacing: CGFloat = 15
        let startX = (size.width - CGFloat(columns) * (cellSize + spacing) + spacing) / 2 + cellSize / 2
        let startY = size.height - 160

        let highestUnlocked = PersistenceManager.shared.highestChapter

        for i in 0..<GameConfig.maxChapters {
            let row = i / columns
            let col = i % columns
            let chapter = i + 1
            let isUnlocked = chapter <= highestUnlocked + 1

            let x = startX + CGFloat(col) * (cellSize + spacing)
            let y = startY - CGFloat(row) * (cellSize + spacing)

            let card = createChapterCard(
                chapter: chapter,
                isUnlocked: isUnlocked,
                isCurrent: chapter == highestUnlocked,
                size: cellSize,
                position: CGPoint(x: x, y: y)
            )
            addChild(card)
        }

        // Total stats
        let persistence = PersistenceManager.shared
        let statsLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        statsLabel.text = "Games: \(persistence.gamesPlayed) | Kills: \(persistence.totalEnemiesKilled)"
        statsLabel.fontSize = 12
        statsLabel.fontColor = .gray
        statsLabel.position = CGPoint(x: size.width / 2, y: 40)
        statsLabel.zPosition = 10
        addChild(statsLabel)
    }

    private func createChapterCard(chapter: Int, isUnlocked: Bool, isCurrent: Bool, size: CGFloat, position: CGPoint) -> SKNode {
        let container = SKNode()
        container.position = position
        container.name = isUnlocked ? "chapter_\(chapter)" : "locked"
        container.zPosition = 10

        let bg = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 10)
        bg.fillColor = isUnlocked ? (isCurrent ? SKColor.systemBlue.withAlphaComponent(0.3) : SKColor(white: 0.15, alpha: 0.9)) : SKColor(white: 0.08, alpha: 0.9)
        bg.strokeColor = isCurrent ? .systemBlue : (isUnlocked ? .gray : SKColor(white: 0.2, alpha: 0.5))
        bg.lineWidth = isCurrent ? 2 : 1
        bg.name = container.name
        container.addChild(bg)

        let numLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        numLabel.text = "\(chapter)"
        numLabel.fontSize = 28
        numLabel.fontColor = isUnlocked ? .white : SKColor(white: 0.3, alpha: 1.0)
        numLabel.verticalAlignmentMode = .center
        numLabel.position = CGPoint(x: 0, y: 5)
        numLabel.name = container.name
        container.addChild(numLabel)

        if !isUnlocked {
            let lockLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            lockLabel.text = "🔒"
            lockLabel.fontSize = 14
            lockLabel.position = CGPoint(x: 0, y: -18)
            lockLabel.name = "locked"
            container.addChild(lockLabel)
        } else {
            let sublabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
            sublabel.text = chapterName(chapter)
            sublabel.fontSize = 9
            sublabel.fontColor = .lightGray
            sublabel.position = CGPoint(x: 0, y: -18)
            sublabel.name = container.name
            container.addChild(sublabel)
        }

        if isCurrent {
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.03, duration: 0.6),
                SKAction.scale(to: 1.0, duration: 0.6)
            ])
            container.run(SKAction.repeatForever(pulse))
        }

        return container
    }

    private func chapterName(_ chapter: Int) -> String {
        let names = [
            "Forest", "Cave", "Ruins", "Swamp", "Desert",
            "Volcano", "Glacier", "Abyss", "Tower", "Shadow",
            "Temple", "Crypt", "Storm", "Inferno", "Void",
            "Nexus", "Cosmic", "Eternal", "Chaos", "Final"
        ]
        return chapter <= names.count ? names[chapter - 1] : "Ch.\(chapter)"
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            if node.name == "backButton" {
                goBack()
                return
            }
            if let name = node.name, name.hasPrefix("chapter_") {
                let chapterStr = name.replacingOccurrences(of: "chapter_", with: "")
                if let chapter = Int(chapterStr) {
                    startChapter(chapter)
                    return
                }
            }
        }
    }

    private func goBack() {
        let menuScene = MainMenuScene(size: size)
        menuScene.scaleMode = .aspectFill
        view?.presentScene(menuScene, transition: SKTransition.push(with: .right, duration: 0.3))
    }

    private func startChapter(_ chapter: Int) {
        PersistenceManager.shared.recordGamePlayed()
        GameManager.shared.currentChapter = chapter
        GameManager.shared.startNewRun()

        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: SKTransition.fade(withDuration: 0.5))
    }
}
