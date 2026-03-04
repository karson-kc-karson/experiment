import SpriteKit

class SpriteGenerator {

    // MARK: - Player Texture
    static func playerTexture(size: CGFloat) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            let rect = CGRect(x: 2, y: 2, width: size - 4, height: size - 4)

            // Body
            context.setFillColor(UIColor.systemBlue.cgColor)
            context.fillEllipse(in: rect)

            // Inner highlight
            let innerRect = rect.insetBy(dx: 6, dy: 6)
            context.setFillColor(UIColor.systemBlue.withAlphaComponent(0.6).cgColor)
            context.fillEllipse(in: innerRect)

            // Hood/cape detail
            context.setFillColor(UIColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 1.0).cgColor)
            let hoodPath = UIBezierPath()
            hoodPath.move(to: CGPoint(x: size * 0.3, y: size * 0.15))
            hoodPath.addCurve(to: CGPoint(x: size * 0.7, y: size * 0.15),
                              controlPoint1: CGPoint(x: size * 0.4, y: size * 0.0),
                              controlPoint2: CGPoint(x: size * 0.6, y: size * 0.0))
            hoodPath.addLine(to: CGPoint(x: size * 0.5, y: size * 0.35))
            hoodPath.close()
            hoodPath.fill()

            // Eyes
            context.setFillColor(UIColor.white.cgColor)
            context.fillEllipse(in: CGRect(x: size * 0.32, y: size * 0.3, width: 5, height: 6))
            context.fillEllipse(in: CGRect(x: size * 0.58, y: size * 0.3, width: 5, height: 6))

            // Bow indicator
            context.setStrokeColor(UIColor.brown.cgColor)
            context.setLineWidth(2)
            let bowPath = UIBezierPath()
            bowPath.move(to: CGPoint(x: size * 0.75, y: size * 0.25))
            bowPath.addCurve(to: CGPoint(x: size * 0.75, y: size * 0.75),
                             controlPoint1: CGPoint(x: size * 0.95, y: size * 0.4),
                             controlPoint2: CGPoint(x: size * 0.95, y: size * 0.6))
            bowPath.stroke()

            // Bowstring
            context.setStrokeColor(UIColor.lightGray.cgColor)
            context.setLineWidth(1)
            context.move(to: CGPoint(x: size * 0.75, y: size * 0.25))
            context.addLine(to: CGPoint(x: size * 0.75, y: size * 0.75))
            context.strokePath()
        }
        return SKTexture(image: image)
    }

    // MARK: - Enemy Textures
    static func enemyTexture(type: EnemyType, size: CGFloat) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            let rect = CGRect(x: 2, y: 2, width: size - 4, height: size - 4)

            context.setFillColor(type.color.cgColor)

            switch type {
            case .melee:
                // Square-ish brute
                let path = UIBezierPath(roundedRect: rect, cornerRadius: 4)
                path.fill()
                // Angry eyes
                context.setFillColor(UIColor.white.cgColor)
                context.fillEllipse(in: CGRect(x: size * 0.25, y: size * 0.3, width: 6, height: 4))
                context.fillEllipse(in: CGRect(x: size * 0.6, y: size * 0.3, width: 6, height: 4))

            case .ranged:
                // Triangle/wizard shape
                let path = UIBezierPath()
                path.move(to: CGPoint(x: size / 2, y: 4))
                path.addLine(to: CGPoint(x: size - 4, y: size - 4))
                path.addLine(to: CGPoint(x: 4, y: size - 4))
                path.close()
                path.fill()
                // Eye
                context.setFillColor(UIColor.yellow.cgColor)
                context.fillEllipse(in: CGRect(x: size * 0.4, y: size * 0.45, width: 7, height: 7))

            case .charger:
                // Diamond/rhombus
                let path = UIBezierPath()
                path.move(to: CGPoint(x: size / 2, y: 2))
                path.addLine(to: CGPoint(x: size - 2, y: size / 2))
                path.addLine(to: CGPoint(x: size / 2, y: size - 2))
                path.addLine(to: CGPoint(x: 2, y: size / 2))
                path.close()
                path.fill()

            case .splitter:
                // Hexagon-ish
                context.fillEllipse(in: rect)
                context.setStrokeColor(UIColor.white.withAlphaComponent(0.5).cgColor)
                context.setLineWidth(1)
                context.strokeEllipse(in: rect.insetBy(dx: 5, dy: 5))

            case .bomber:
                // Circle with fuse
                context.fillEllipse(in: rect)
                context.setStrokeColor(UIColor.red.cgColor)
                context.setLineWidth(2)
                context.move(to: CGPoint(x: size / 2, y: 4))
                context.addLine(to: CGPoint(x: size / 2, y: -2))
                context.strokePath()
                // Spark
                context.setFillColor(UIColor.orange.cgColor)
                context.fillEllipse(in: CGRect(x: size / 2 - 2, y: -4, width: 4, height: 4))

            case .sniper:
                // Tall thin shape
                let path = UIBezierPath(roundedRect: CGRect(x: size * 0.3, y: 2, width: size * 0.4, height: size - 4), cornerRadius: 3)
                path.fill()
                // Scope eye
                context.setStrokeColor(UIColor.red.cgColor)
                context.setLineWidth(1.5)
                context.strokeEllipse(in: CGRect(x: size * 0.35, y: size * 0.25, width: size * 0.3, height: size * 0.3))
                context.setFillColor(UIColor.red.cgColor)
                context.fillEllipse(in: CGRect(x: size * 0.45, y: size * 0.35, width: size * 0.1, height: size * 0.1))
            }
        }
        return SKTexture(image: image)
    }

    // MARK: - Boss Textures
    static func bossTexture(type: BossType, size: CGFloat) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { ctx in
            let context = ctx.cgContext
            let rect = CGRect(x: 4, y: 4, width: size - 8, height: size - 8)

            context.setFillColor(type.color.cgColor)

            switch type {
            case .titan:
                let path = UIBezierPath(roundedRect: rect, cornerRadius: 8)
                path.fill()
                // Crown
                context.setFillColor(UIColor.yellow.cgColor)
                for i in 0..<3 {
                    let x = size * 0.25 + CGFloat(i) * size * 0.2
                    let crownPath = UIBezierPath()
                    crownPath.move(to: CGPoint(x: x, y: 8))
                    crownPath.addLine(to: CGPoint(x: x + 6, y: 0))
                    crownPath.addLine(to: CGPoint(x: x + 12, y: 8))
                    crownPath.fill()
                }
                // Eyes
                context.setFillColor(UIColor.yellow.cgColor)
                context.fillEllipse(in: CGRect(x: size * 0.25, y: size * 0.35, width: 10, height: 8))
                context.fillEllipse(in: CGRect(x: size * 0.6, y: size * 0.35, width: 10, height: 8))

            case .sorcerer:
                context.fillEllipse(in: rect)
                // Magic circle
                context.setStrokeColor(UIColor.cyan.cgColor)
                context.setLineWidth(2)
                context.strokeEllipse(in: rect.insetBy(dx: 8, dy: 8))
                // Star eye
                let star = UIBezierPath()
                let cx = size / 2
                let cy = size * 0.4
                for i in 0..<5 {
                    let angle = CGFloat(i) * (4 * .pi / 5) - .pi / 2
                    let point = CGPoint(x: cx + 8 * cos(angle), y: cy + 8 * sin(angle))
                    if i == 0 { star.move(to: point) } else { star.addLine(to: point) }
                }
                star.close()
                UIColor.cyan.setFill()
                star.fill()

            case .berserker:
                // Spiky shape
                let path = UIBezierPath()
                let cx = size / 2
                let cy = size / 2
                let outerR = (size - 8) / 2
                let innerR = outerR * 0.6
                let points = 8
                for i in 0..<(points * 2) {
                    let angle = CGFloat(i) * .pi / CGFloat(points) - .pi / 2
                    let r = i % 2 == 0 ? outerR : innerR
                    let point = CGPoint(x: cx + r * cos(angle), y: cy + r * sin(angle))
                    if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                path.close()
                path.fill()
                // Rage eyes
                context.setFillColor(UIColor.yellow.cgColor)
                context.fillEllipse(in: CGRect(x: size * 0.3, y: size * 0.35, width: 8, height: 5))
                context.fillEllipse(in: CGRect(x: size * 0.55, y: size * 0.35, width: 8, height: 5))
            }

            // Boss border
            context.setStrokeColor(UIColor.yellow.withAlphaComponent(0.5).cgColor)
            context.setLineWidth(2)
            context.strokeEllipse(in: CGRect(x: 2, y: 2, width: size - 4, height: size - 4))
        }
        return SKTexture(image: image)
    }

    // MARK: - Projectile Textures
    static func projectileTexture(isPlayer: Bool, size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let context = ctx.cgContext

            if isPlayer {
                // Arrow
                context.setFillColor(UIColor.systemYellow.cgColor)
                let arrowPath = UIBezierPath()
                arrowPath.move(to: CGPoint(x: size.width / 2, y: 0))
                arrowPath.addLine(to: CGPoint(x: size.width, y: size.height * 0.3))
                arrowPath.addLine(to: CGPoint(x: size.width * 0.65, y: size.height * 0.25))
                arrowPath.addLine(to: CGPoint(x: size.width * 0.65, y: size.height))
                arrowPath.addLine(to: CGPoint(x: size.width * 0.35, y: size.height))
                arrowPath.addLine(to: CGPoint(x: size.width * 0.35, y: size.height * 0.25))
                arrowPath.addLine(to: CGPoint(x: 0, y: size.height * 0.3))
                arrowPath.close()
                arrowPath.fill()
            } else {
                // Enemy projectile - red orb
                context.setFillColor(UIColor.systemRed.cgColor)
                context.fillEllipse(in: CGRect(origin: .zero, size: size))
                context.setFillColor(UIColor.orange.cgColor)
                let inner = CGRect(x: 2, y: 2, width: size.width - 4, height: size.height - 4)
                context.fillEllipse(in: inner)
            }
        }
        return SKTexture(image: image)
    }

    // MARK: - Background Tile
    static func floorTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let context = ctx.cgContext

            // Dark floor
            context.setFillColor(UIColor(red: 0.12, green: 0.12, blue: 0.15, alpha: 1.0).cgColor)
            context.fill(CGRect(origin: .zero, size: size))

            // Subtle grid
            context.setStrokeColor(UIColor(white: 0.18, alpha: 1.0).cgColor)
            context.setLineWidth(0.5)
            let gridSize: CGFloat = 40
            var x: CGFloat = 0
            while x <= size.width {
                context.move(to: CGPoint(x: x, y: 0))
                context.addLine(to: CGPoint(x: x, y: size.height))
                x += gridSize
            }
            var y: CGFloat = 0
            while y <= size.height {
                context.move(to: CGPoint(x: 0, y: y))
                context.addLine(to: CGPoint(x: size.width, y: y))
                y += gridSize
            }
            context.strokePath()
        }
        return SKTexture(image: image)
    }
}
