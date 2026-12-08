import CoreGraphics

/// Tuning knobs in one place, so gameplay tweaks don't mean hunting through files.
enum GameConfig {
    /// Logical scene size in points (an iPhone in landscape). The scene scales to fill the screen.
    static let sceneSize = CGSize(width: 844, height: 390)

    static let groundHeight: CGFloat = 70
    /// Where the slime sits horizontally, as a fraction of the screen width.
    static let slimeXFraction: CGFloat = 0.25

    /// World gravity (SpriteKit units, roughly m/s^2).
    static let gravity: CGFloat = -12
    /// SpriteKit physics uses 150 points per meter, so gravity in points/s^2 is this.
    static let gravityPointsPerSecond: CGFloat = -gravity * 150

    /// Charged jump: a quick tap gives the smallest jump, holding builds up to the biggest.
    /// Heights are in points, measured from where the slime stands.
    static let minJumpHeight: CGFloat = 70
    static let maxJumpHeight: CGFloat = 230
    /// Seconds of holding to reach a full charge.
    static let chargeDuration: Double = 0.6
    /// How much the slime squashes down at full charge (0.25 = 25% shorter).
    static let chargeSquash: CGFloat = 0.25

    /// Launch speed (points per second) for a charge between 0 and 1.
    static func jumpVelocity(charge: CGFloat) -> CGFloat {
        let clamped = min(max(charge, 0), 1)
        let height = minJumpHeight + (maxJumpHeight - minJumpHeight) * clamped
        // v^2 = 2gh
        return (2 * gravityPointsPerSecond * height).squareRoot()
    }

    /// How high (points) a jump launched at `velocity` will rise.
    static func jumpHeight(velocity: CGFloat) -> CGFloat {
        velocity * velocity / (2 * gravityPointsPerSecond)
    }

    /// How fast the world scrolls left, in points per second.
    static let runSpeed: CGFloat = 280

    /// Placeholder: switch biome every this many points of distance.
    static let biomeLength: CGFloat = 4000
}

/// Physics category bit masks.
enum PhysicsCategory {
    static let none: UInt32 = 0
    static let slime: UInt32 = 1 << 0
    static let ground: UInt32 = 1 << 1
    static let obstacle: UInt32 = 1 << 2
}
