import SpriteKit

/// Placeholder game scene: the slime runs along scrolling ground and jumps on tap.
/// Obstacles, scoring and game over come in the next step.
final class GameScene: SKScene {
    private let slime = Slime()
    private let groundNode = SKSpriteNode()
    private var groundStripes: [SKSpriteNode] = []
    private let distanceLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let biomeLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")

    private var biome: Biome = .forest
    private var distance: CGFloat = 0
    private var lastUpdateTime: TimeInterval = 0
    private var isSetUp = false

    private let stripeWidth: CGFloat = 40
    private let stripeSpacing: CGFloat = 120

    // MARK: - Setup

    override func didMove(to view: SKView) {
        guard !isSetUp else { return }
        isSetUp = true

        physicsWorld.gravity = CGVector(dx: 0, dy: GameConfig.gravity)
        buildGround()
        buildSlime()
        buildHUD()
        apply(biome: biome)
    }

    private func buildGround() {
        let height = GameConfig.groundHeight
        groundNode.size = CGSize(width: size.width, height: height)
        groundNode.anchorPoint = .zero
        groundNode.position = .zero
        groundNode.zPosition = 1
        addChild(groundNode)

        // Solid floor the slime lands on.
        let floor = SKNode()
        floor.physicsBody = SKPhysicsBody(
            edgeFrom: CGPoint(x: -size.width, y: height),
            to: CGPoint(x: size.width * 2, y: height)
        )
        floor.physicsBody?.categoryBitMask = PhysicsCategory.ground
        floor.physicsBody?.friction = 0
        addChild(floor)

        // Stripes that scroll left so the ground looks like it is moving.
        var x: CGFloat = 0
        while x < size.width + stripeSpacing {
            let stripe = SKSpriteNode(color: .clear, size: CGSize(width: stripeWidth, height: height * 0.35))
            stripe.anchorPoint = CGPoint(x: 0, y: 1)
            stripe.position = CGPoint(x: x, y: height - 6)
            stripe.zPosition = 2
            addChild(stripe)
            groundStripes.append(stripe)
            x += stripeSpacing
        }
    }

    private func buildSlime() {
        slime.position = CGPoint(
            x: size.width * GameConfig.slimeXFraction,
            y: GameConfig.groundHeight + Slime.bodySize.height / 2
        )
        slime.zPosition = 10
        addChild(slime)
    }

    private func buildHUD() {
        distanceLabel.fontSize = 22
        distanceLabel.horizontalAlignmentMode = .left
        distanceLabel.verticalAlignmentMode = .top
        distanceLabel.position = CGPoint(x: 24, y: size.height - 16)
        distanceLabel.zPosition = 100
        addChild(distanceLabel)

        biomeLabel.fontSize = 16
        biomeLabel.horizontalAlignmentMode = .right
        biomeLabel.verticalAlignmentMode = .top
        biomeLabel.position = CGPoint(x: size.width - 24, y: size.height - 18)
        biomeLabel.zPosition = 100
        addChild(biomeLabel)
    }

    private func apply(biome: Biome) {
        self.biome = biome
        backgroundColor = biome.skyColor
        groundNode.color = biome.groundColor
        groundStripes.forEach { $0.color = biome.stripeColor }
        biomeLabel.text = biome.displayName
        let textColor: SKColor = biome == .dungeon ? .white : SKColor(white: 0.1, alpha: 1)
        distanceLabel.fontColor = textColor
        biomeLabel.fontColor = textColor
    }

    // MARK: - Input

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isSlimeOnGround {
            slime.jump()
        }
    }

    private var isSlimeOnGround: Bool {
        let feet = slime.position.y - Slime.bodySize.height / 2
        let falling = slime.physicsBody?.velocity.dy ?? 0
        return feet <= GameConfig.groundHeight + 2 && falling <= 1
    }

    // MARK: - Game loop

    override func update(_ currentTime: TimeInterval) {
        let dt = lastUpdateTime == 0 ? 0 : min(currentTime - lastUpdateTime, 1.0 / 30.0)
        lastUpdateTime = currentTime
        let dx = GameConfig.runSpeed * CGFloat(dt)

        // Scroll the ground stripes and wrap them around.
        let span = stripeSpacing * CGFloat(groundStripes.count)
        for stripe in groundStripes {
            stripe.position.x -= dx
            if stripe.position.x < -stripeWidth {
                stripe.position.x += span
            }
        }

        // Keep the slime pinned horizontally; the world moves, not the slime.
        slime.position.x = size.width * GameConfig.slimeXFraction

        distance += dx
        distanceLabel.text = "\(Int(distance / 10)) m"

        // Placeholder biome cycling so you can see the environments change.
        let biomeIndex = Int(distance / GameConfig.biomeLength) % Biome.allCases.count
        let startIndex = Biome.allCases.firstIndex(of: .forest)!
        let target = Biome.allCases[(startIndex + biomeIndex) % Biome.allCases.count]
        if target != biome {
            apply(biome: target)
        }
    }
}
