import SpriteKit

/// The player. A placeholder green block until we have slime art.
///
/// The node itself only carries the physics body. The visible block is a child
/// anchored at its bottom edge, so squashing it while charging a jump keeps the
/// slime's feet planted on the ground.
final class Slime: SKNode {
    static let bodySize = CGSize(width: 44, height: 36)

    private let sprite = SKSpriteNode(color: .systemGreen, size: Slime.bodySize)

    override init() {
        super.init()
        name = "slime"

        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.position = CGPoint(x: 0, y: -Slime.bodySize.height / 2)
        addChild(sprite)

        let body = SKPhysicsBody(rectangleOf: Slime.bodySize)
        body.allowsRotation = false
        body.restitution = 0
        body.friction = 0
        body.linearDamping = 0
        body.categoryBitMask = PhysicsCategory.slime
        body.collisionBitMask = PhysicsCategory.ground
        body.contactTestBitMask = PhysicsCategory.ground | PhysicsCategory.obstacle
        physicsBody = body
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    /// Squash the slime down as the jump charges. `charge` goes from 0 to 1.
    func showCharge(_ charge: CGFloat) {
        sprite.removeAction(forKey: "jump")
        let squash = GameConfig.chargeSquash * charge
        sprite.xScale = 1 + squash * 0.6
        sprite.yScale = 1 - squash
    }

    /// Launch upward at `velocity` points per second.
    func jump(velocity: CGFloat) {
        physicsBody?.velocity = CGVector(dx: 0, dy: velocity)
        // Little squash-and-stretch so the jump feels springy.
        sprite.run(.sequence([
            .scaleX(to: 0.85, y: 1.2, duration: 0.08),
            .scale(to: 1.0, duration: 0.12),
        ]), withKey: "jump")
    }
}
