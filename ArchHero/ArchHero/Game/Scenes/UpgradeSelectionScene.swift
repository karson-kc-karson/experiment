import SpriteKit

class UpgradeSelectionScene: SKNode {

    private weak var gameScene: GameScene?
    private var abilities: [Ability] = []

    init(size: CGSize, gameScene: GameScene) {
        self.gameScene = gameScene
        super.init()
        self.name = "upgradeOverlay"
        self.isUserInteractionEnabled = true

        abilities = AbilitySystem.getRandomAbilities(count: 3)
        setupUI(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI(size: CGSize) {
        // Dim background
        let overlay = SKShapeNode(rectOf: size)
        overlay.fillColor = SKColor.black.withAlphaComponent(0.7)
        overlay.strokeColor = .clear
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = 0
        addChild(overlay)

        // Title
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "LEVEL UP!"
        title.fontSize = 32
        title.fontColor = .systemYellow
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.78)
        title.zPosition = 1
        addChild(title)

        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitle.text = "Choose an ability"
        subtitle.fontSize = 14
        subtitle.fontColor = .lightGray
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.73)
        subtitle.zPosition = 1
        addChild(subtitle)

        // Ability cards
        let cardWidth: CGFloat = size.width - 60
        let cardHeight: CGFloat = 90
        let startY = size.height * 0.6

        for (index, ability) in abilities.enumerated() {
            let card = createAbilityCard(
                ability: ability,
                size: CGSize(width: cardWidth, height: cardHeight),
                position: CGPoint(x: size.width / 2, y: startY - CGFloat(index) * (cardHeight + 15)),
                index: index
            )
            addChild(card)

            // Animate in
            card.alpha = 0
            card.setScale(0.8)
            let delay = SKAction.wait(forDuration: 0.1 * Double(index))
            let appear = SKAction.group([
                SKAction.fadeIn(withDuration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])
            card.run(SKAction.sequence([delay, appear]))
        }
    }

    private func createAbilityCard(ability: Ability, size: CGSize, position: CGPoint, index: Int) -> SKNode {
        let container = SKNode()
        container.position = position
        container.name = "ability_\(index)"
        container.zPosition = 1

        // Card background
        let bg = SKShapeNode(rectOf: size, cornerRadius: 12)
        bg.fillColor = SKColor(white: 0.15, alpha: 0.95)
        bg.strokeColor = ability.color.withAlphaComponent(0.6)
        bg.lineWidth = 2
        bg.name = "ability_\(index)"
        container.addChild(bg)

        // Rarity stripe
        let stripe = SKShapeNode(rectOf: CGSize(width: 4, height: size.height - 16), cornerRadius: 2)
        stripe.fillColor = ability.color
        stripe.strokeColor = .clear
        stripe.position = CGPoint(x: -size.width / 2 + 14, y: 0)
        stripe.name = "ability_\(index)"
        container.addChild(stripe)

        // Icon
        let iconBg = SKShapeNode(circleOfRadius: 22)
        iconBg.fillColor = ability.color.withAlphaComponent(0.2)
        iconBg.strokeColor = ability.color
        iconBg.lineWidth = 1.5
        iconBg.position = CGPoint(x: -size.width / 2 + 50, y: 0)
        iconBg.name = "ability_\(index)"
        container.addChild(iconBg)

        let iconLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        iconLabel.text = ability.iconSymbol
        iconLabel.fontSize = 12
        iconLabel.fontColor = ability.color
        iconLabel.verticalAlignmentMode = .center
        iconLabel.name = "ability_\(index)"
        iconBg.addChild(iconLabel)

        // Title
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = ability.rawValue
        titleLabel.fontSize = 18
        titleLabel.fontColor = .white
        titleLabel.horizontalAlignmentMode = .left
        titleLabel.position = CGPoint(x: -size.width / 2 + 85, y: 10)
        titleLabel.name = "ability_\(index)"
        container.addChild(titleLabel)

        // Description
        let descLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
        descLabel.text = ability.description
        descLabel.fontSize = 13
        descLabel.fontColor = .lightGray
        descLabel.horizontalAlignmentMode = .left
        descLabel.position = CGPoint(x: -size.width / 2 + 85, y: -12)
        descLabel.name = "ability_\(index)"
        container.addChild(descLabel)

        // Rarity label
        let rarityLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        rarityLabel.text = ability.rarity == .epic ? "EPIC" : (ability.rarity == .rare ? "RARE" : "COMMON")
        rarityLabel.fontSize = 10
        rarityLabel.fontColor = ability.color
        rarityLabel.horizontalAlignmentMode = .right
        rarityLabel.position = CGPoint(x: size.width / 2 - 15, y: -25)
        rarityLabel.name = "ability_\(index)"
        container.addChild(rarityLabel)

        return container
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = self.nodes(at: location)

        for node in nodes {
            guard let name = node.name, name.hasPrefix("ability_") else { continue }
            let indexStr = name.replacingOccurrences(of: "ability_", with: "")
            guard let index = Int(indexStr), index < abilities.count else { continue }

            let ability = abilities[index]
            selectAbility(ability, cardName: name)
            return
        }
    }

    private func selectAbility(_ ability: Ability, cardName: String) {
        // Flash the selected card
        enumerateChildNodes(withName: cardName) { node, _ in
            if let shape = node as? SKShapeNode {
                shape.fillColor = ability.color.withAlphaComponent(0.3)
            }
        }

        // Fade out and apply
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let apply = SKAction.run { [weak self] in
            self?.gameScene?.applyAbility(ability)
            self?.removeFromParent()
        }
        run(SKAction.sequence([fadeOut, apply]))
    }
}
