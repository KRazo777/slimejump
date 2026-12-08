import SpriteKit

/// The player. A placeholder green block until we have slime art.
final class Slime: SKSpriteNode {
    static let bodySize = CGSize(width: 44, height: 36)

    init() {
        super.init(texture: nil, color: .systemGreen, size: Slime.bodySize)
        name = "slime"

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

    func jump() {
        physicsBody?.velocity = CGVector(dx: 0, dy: GameConfig.jumpVelocity)
        // Little squash-and-stretch so the jump feels springy.
        run(.sequence([
            .scaleX(to: 0.85, y: 1.2, duration: 0.08),
            .scale(to: 1.0, duration: 0.12),
        ]))
    }
}
