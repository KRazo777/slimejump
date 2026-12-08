import SpriteKit

/// Shows where a charged jump will go: a dotted arc of the path the slime will
/// take over the ground, ending in a ghost outline at the top of the jump.
///
/// The arc is drawn in the slime's frame of reference. The slime stays put while
/// the world scrolls left, so relative to the ground (and anything coming at it)
/// the slime travels right at `runSpeed` while it is in the air.
final class JumpIndicator: SKNode {
    private let dotCount = 14
    private var dots: [SKShapeNode] = []
    private let apexGhost = SKShapeNode(rectOf: Slime.bodySize, cornerRadius: 6)

    override init() {
        super.init()
        zPosition = 9
        isHidden = true

        for i in 0..<dotCount {
            let dot = SKShapeNode(circleOfRadius: 3.5)
            dot.fillColor = .white
            dot.strokeColor = SKColor(white: 0, alpha: 0.35)
            dot.lineWidth = 1
            // Fade the dots out toward the end of the arc.
            dot.alpha = 0.95 - 0.5 * CGFloat(i) / CGFloat(dotCount)
            addChild(dot)
            dots.append(dot)
        }

        apexGhost.fillColor = SKColor(white: 1, alpha: 0.25)
        apexGhost.strokeColor = .white
        apexGhost.lineWidth = 2
        addChild(apexGhost)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    /// Redraw for a jump with launch speed `velocity` (points per second),
    /// starting from the slime's current center. Call with the indicator
    /// positioned at the slime.
    func update(velocity: CGFloat, charge: CGFloat) {
        let g = GameConfig.gravityPointsPerSecond
        let flightTime = 2 * velocity / g

        // Dots cover the rising half and most of the fall, so the arc shows both
        // how high and how far the slime will go.
        for (i, dot) in dots.enumerated() {
            let t = flightTime * CGFloat(i + 1) / CGFloat(dotCount + 1)
            dot.position = CGPoint(
                x: GameConfig.runSpeed * t,
                y: velocity * t - 0.5 * g * t * t
            )
        }

        let apexTime = velocity / g
        apexGhost.position = CGPoint(
            x: GameConfig.runSpeed * apexTime,
            y: GameConfig.jumpHeight(velocity: velocity)
        )
        // The ghost turns from white to gold as the charge fills up.
        apexGhost.strokeColor = charge >= 1 ? .systemYellow : .white
    }
}
