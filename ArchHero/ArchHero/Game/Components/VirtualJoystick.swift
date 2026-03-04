import SpriteKit

class VirtualJoystick: SKNode {

    private let baseRadius: CGFloat = 60
    private let thumbRadius: CGFloat = 25
    private var baseCircle: SKShapeNode!
    private var thumbCircle: SKShapeNode!

    var joystickDirection: CGVector = .zero
    var isActive: Bool = false

    override init() {
        super.init()
        self.zPosition = 1000
        self.isUserInteractionEnabled = false
        self.alpha = 0
        setupVisuals()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupVisuals() {
        baseCircle = SKShapeNode(circleOfRadius: baseRadius)
        baseCircle.fillColor = SKColor.white.withAlphaComponent(0.15)
        baseCircle.strokeColor = SKColor.white.withAlphaComponent(0.3)
        baseCircle.lineWidth = 2
        addChild(baseCircle)

        thumbCircle = SKShapeNode(circleOfRadius: thumbRadius)
        thumbCircle.fillColor = SKColor.white.withAlphaComponent(0.4)
        thumbCircle.strokeColor = SKColor.white.withAlphaComponent(0.6)
        thumbCircle.lineWidth = 2
        addChild(thumbCircle)
    }

    func show(at position: CGPoint) {
        self.position = position
        self.alpha = 1
        isActive = true
        thumbCircle.position = .zero
        joystickDirection = .zero
    }

    func hide() {
        self.alpha = 0
        isActive = false
        joystickDirection = .zero
        thumbCircle.position = .zero
    }

    func updateThumb(touchPosition: CGPoint) {
        let localPos = CGPoint(
            x: touchPosition.x - position.x,
            y: touchPosition.y - position.y
        )

        let distance = hypot(localPos.x, localPos.y)
        let maxDistance = baseRadius

        var clampedPos = localPos
        if distance > maxDistance {
            clampedPos.x = localPos.x / distance * maxDistance
            clampedPos.y = localPos.y / distance * maxDistance
        }

        thumbCircle.position = clampedPos

        let normalizedDistance = min(distance, maxDistance) / maxDistance
        if normalizedDistance > 0.1 {
            joystickDirection = CGVector(
                dx: clampedPos.x / maxDistance,
                dy: clampedPos.y / maxDistance
            )
        } else {
            joystickDirection = .zero
        }
    }
}
