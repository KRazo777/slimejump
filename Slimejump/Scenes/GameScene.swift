import SpriteKit

/// Placeholder game scene: the slime runs along scrolling ground. Tap for a small hop,
/// or hold to charge a higher jump; a dotted arc shows where the jump will land.
/// Obstacles, scoring and game over come in the next step.
final class GameScene: SKScene {
    private let slime = Slime()
    private let groundNode = SKSpriteNode()
    private var groundStripes: [SKSpriteNode] = []
    private let distanceLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let biomeLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
    private let jumpIndicator = JumpIndicator()
    /// Debug builds only: shows the jump state so input bugs are easy to spot on device.
    private let debugLabel = SKLabelNode(fontNamed: "Menlo")
    private let fullChargeHaptic = UIImpactFeedbackGenerator(style: .light)

    /// The finger currently held down, if any. Other fingers are ignored.
    private var heldTouch: UITouch?
    /// True while the slime is on the ground building up a jump.
    private var isCharging = false
    private var chargeTime: TimeInterval = 0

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
        addChild(jumpIndicator)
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

        #if DEBUG
        debugLabel.fontSize = 11
        debugLabel.horizontalAlignmentMode = .left
        debugLabel.verticalAlignmentMode = .bottom
        debugLabel.position = CGPoint(x: 8, y: 6)
        debugLabel.zPosition = 100
        debugLabel.fontColor = .white
        addChild(debugLabel)
        #endif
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
        // Drop a finger we never heard lift, so a missed end event can't block new jumps.
        if let held = heldTouch, held.phase == .ended || held.phase == .cancelled {
            fingerLifted()
        }
        guard heldTouch == nil, let touch = touches.first else { return }
        heldTouch = touch
        // If the slime is in the air, charging starts in update() the moment it
        // lands, so a press made just before landing still counts.
        if isSlimeOnGround {
            startCharging()
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        fingerLiftedIfAllUp(event)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        fingerLiftedIfAllUp(event)
    }

    /// Release once no finger is still touching the screen. This doesn't depend on
    /// matching UITouch objects, so a mismatched end event can't leave the jump stuck.
    private func fingerLiftedIfAllUp(_ event: UIEvent?) {
        let stillDown = event?.allTouches?.contains {
            $0.phase != .ended && $0.phase != .cancelled
        } ?? false
        if !stillDown {
            fingerLifted()
        }
    }

    private func fingerLifted() {
        heldTouch = nil
        if isCharging {
            releaseJump()
        }
    }

    private var chargeFraction: CGFloat {
        CGFloat(min(chargeTime / GameConfig.chargeDuration, 1))
    }

    private func startCharging() {
        isCharging = true
        chargeTime = 0
        fullChargeHaptic.prepare()
        jumpIndicator.isHidden = false
        updateCharge(dt: 0)
    }

    private func updateCharge(dt: TimeInterval) {
        let wasFull = chargeFraction >= 1
        chargeTime += dt
        let charge = chargeFraction
        if charge >= 1 && !wasFull {
            fullChargeHaptic.impactOccurred()
        }
        slime.showCharge(charge)
        jumpIndicator.position = slime.position
        jumpIndicator.update(velocity: GameConfig.jumpVelocity(charge: charge), charge: charge)
    }

    private func releaseJump() {
        let velocity = GameConfig.jumpVelocity(charge: chargeFraction)
        stopCharging()
        slime.jump(velocity: velocity)
    }

    private func stopCharging() {
        isCharging = false
        chargeTime = 0
        slime.showCharge(0)
        jumpIndicator.isHidden = true
    }

    private var isSlimeOnGround: Bool {
        let feet = slime.position.y - Slime.bodySize.height / 2
        let falling = slime.physicsBody?.velocity.dy ?? 0
        // Generous margins: physics settles a few points off and with a little jitter.
        return feet <= GameConfig.groundHeight + 6 && falling <= 30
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

        // Safety net: if the slime ever ends up below the floor, put it back on it.
        if slime.position.y - Slime.bodySize.height / 2 < GameConfig.groundHeight - 8 {
            slime.position.y = GameConfig.groundHeight + Slime.bodySize.height / 2
            slime.physicsBody?.velocity = .zero
        }

        // Catch a lifted finger even if no end event arrived.
        if let held = heldTouch, held.phase == .ended || held.phase == .cancelled {
            fingerLifted()
        }

        // Charged jump: start charging once a held finger and the ground meet.
        if heldTouch != nil && !isCharging && isSlimeOnGround {
            startCharging()
        }
        if isCharging {
            updateCharge(dt: dt)
        }

        #if DEBUG
        let dy = Int(slime.physicsBody?.velocity.dy ?? 0)
        let feet = Int(slime.position.y - Slime.bodySize.height / 2)
        debugLabel.text = "ground:\(isSlimeOnGround) held:\(heldTouch != nil) charging:\(isCharging) feet:\(feet) dy:\(dy)"
        #endif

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
