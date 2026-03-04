import SpriteKit

class MainMenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1.0)
        setupUI()
        animateBackground()
    }

    private func setupUI() {
        // Title
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "ARCH HERO"
        title.fontSize = 48
        title.fontColor = .systemYellow
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        title.zPosition = 10
        addChild(title)

        let titleGlow = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleGlow.text = "ARCH HERO"
        titleGlow.fontSize = 48
        titleGlow.fontColor = SKColor.systemOrange.withAlphaComponent(0.3)
        titleGlow.position = CGPoint(x: size.width / 2 + 2, y: size.height * 0.72 - 2)
        titleGlow.zPosition = 9
        addChild(titleGlow)

        // Subtitle
        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitle.text = "Survive the Dungeon"
        subtitle.fontSize = 16
        subtitle.fontColor = .lightGray
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.66)
        addChild(subtitle)

        // Player preview
        let playerPreview = SKSpriteNode(
            texture: SpriteGenerator.playerTexture(size: 80),
            size: CGSize(width: 80, height: 80)
        )
        playerPreview.position = CGPoint(x: size.width / 2, y: size.height * 0.52)
        playerPreview.zPosition = 10
        addChild(playerPreview)

        let float = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 10, duration: 1.0),
            SKAction.moveBy(x: 0, y: -10, duration: 1.0)
        ])
        playerPreview.run(SKAction.repeatForever(float))

        // Play button
        let playButton = createButton(
            text: "PLAY",
            position: CGPoint(x: size.width / 2, y: size.height * 0.35),
            color: .systemGreen,
            name: "playButton"
        )
        addChild(playButton)

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        playButton.run(SKAction.repeatForever(pulse))

        // Chapter select button
        let chapterButton = createButton(
            text: "CHAPTERS",
            position: CGPoint(x: size.width / 2, y: size.height * 0.25),
            color: .systemBlue,
            name: "chapterButton"
        )
        addChild(chapterButton)

        // Stats display
        let persistence = PersistenceManager.shared
        let statsText = "Best: Chapter \(persistence.highestChapter) Room \(persistence.highestRoom)"
        let statsLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        statsLabel.text = statsText
        statsLabel.fontSize = 13
        statsLabel.fontColor = .gray
        statsLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.15)
        addChild(statsLabel)

        // Coin display
        let coinLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        coinLabel.text = "\(persistence.totalCoins) coins"
        coinLabel.fontSize = 16
        coinLabel.fontColor = .systemYellow
        coinLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.11)
        addChild(coinLabel)

        // Settings button
        let settingsButton = createSmallButton(
            text: "Sound: \(AudioManager.shared.muted ? "OFF" : "ON")",
            position: CGPoint(x: size.width / 2, y: size.height * 0.06),
            name: "settingsButton"
        )
        addChild(settingsButton)

        // Version
        let version = SKLabelNode(fontNamed: "AvenirNext-Regular")
        version.text = "v1.0.0"
        version.fontSize = 10
        version.fontColor = SKColor.gray.withAlphaComponent(0.5)
        version.position = CGPoint(x: size.width / 2, y: 20)
        addChild(version)
    }

    private func createButton(text: String, position: CGPoint, color: SKColor, name: String) -> SKNode {
        let container = SKNode()
        container.position = position
        container.name = name

        let bg = SKShapeNode(rectOf: CGSize(width: 220, height: 55), cornerRadius: 12)
        bg.fillColor = color
        bg.strokeColor = color.withAlphaComponent(0.5)
        bg.lineWidth = 2
        bg.name = name
        container.addChild(bg)

        let shadow = SKShapeNode(rectOf: CGSize(width: 220, height: 55), cornerRadius: 12)
        shadow.fillColor = SKColor.black.withAlphaComponent(0.3)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 2, y: -2)
        shadow.zPosition = -1
        shadow.name = name
        container.addChild(shadow)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = 22
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.name = name
        container.addChild(label)

        return container
    }

    private func createSmallButton(text: String, position: CGPoint, name: String) -> SKNode {
        let container = SKNode()
        container.position = position
        container.name = name

        let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
        label.text = text
        label.fontSize = 14
        label.fontColor = .lightGray
        label.verticalAlignmentMode = .center
        label.name = name
        container.addChild(label)

        return container
    }

    private func animateBackground() {
        // Floating particles in background
        let emitParticle = SKAction.run { [weak self] in
            guard let self = self else { return }
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...3))
            particle.fillColor = SKColor.white.withAlphaComponent(CGFloat.random(in: 0.05...0.15))
            particle.strokeColor = .clear
            particle.position = CGPoint(
                x: CGFloat.random(in: 0...self.size.width),
                y: -10
            )
            particle.zPosition = 1
            self.addChild(particle)

            let move = SKAction.moveBy(x: CGFloat.random(in: -30...30), y: self.size.height + 20, duration: Double.random(in: 4...8))
            let fade = SKAction.fadeOut(withDuration: 1.0)
            let seq = SKAction.sequence([move, fade, SKAction.removeFromParent()])
            particle.run(seq)
        }

        let wait = SKAction.wait(forDuration: 0.3)
        run(SKAction.repeatForever(SKAction.sequence([emitParticle, wait])))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            if node.name == "playButton" {
                startGame(chapter: GameManager.shared.highestChapter > 1 ? GameManager.shared.highestChapter : 1)
                return
            }
            if node.name == "chapterButton" {
                showChapterMap()
                return
            }
            if node.name == "settingsButton" {
                AudioManager.shared.toggleMute()
                PersistenceManager.shared.isMuted = AudioManager.shared.muted
                PersistenceManager.shared.saveData()
                // Refresh scene
                let scene = MainMenuScene(size: size)
                scene.scaleMode = .aspectFill
                view?.presentScene(scene, transition: SKTransition.fade(withDuration: 0.2))
                return
            }
        }
    }

    private func startGame(chapter: Int) {
        PersistenceManager.shared.recordGamePlayed()
        GameManager.shared.currentChapter = chapter
        GameManager.shared.startNewRun()

        let gameScene = GameScene(size: size)
        gameScene.scaleMode = .aspectFill
        view?.presentScene(gameScene, transition: SKTransition.fade(withDuration: 0.5))
    }

    private func showChapterMap() {
        let mapScene = ChapterMapScene(size: size)
        mapScene.scaleMode = .aspectFill
        view?.presentScene(mapScene, transition: SKTransition.push(with: .left, duration: 0.3))
    }
}
