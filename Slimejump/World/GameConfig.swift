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
    /// Upward speed applied when the slime jumps, in points per second.
    static let jumpVelocity: CGFloat = 720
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
