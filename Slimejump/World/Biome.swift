import SpriteKit

/// The medieval environments the run passes through.
/// Placeholder colors for now; real background art will replace them.
enum Biome: CaseIterable {
    case dungeon
    case forest
    case village
    case castle

    var displayName: String {
        switch self {
        case .dungeon: return "Dungeon"
        case .forest:  return "Forest"
        case .village: return "Village"
        case .castle:  return "Castle"
        }
    }

    var skyColor: SKColor {
        switch self {
        case .dungeon: return SKColor(red: 0.12, green: 0.10, blue: 0.14, alpha: 1)
        case .forest:  return SKColor(red: 0.55, green: 0.78, blue: 0.62, alpha: 1)
        case .village: return SKColor(red: 0.62, green: 0.80, blue: 0.95, alpha: 1)
        case .castle:  return SKColor(red: 0.42, green: 0.45, blue: 0.62, alpha: 1)
        }
    }

    var groundColor: SKColor {
        switch self {
        case .dungeon: return SKColor(red: 0.30, green: 0.28, blue: 0.30, alpha: 1)
        case .forest:  return SKColor(red: 0.30, green: 0.45, blue: 0.20, alpha: 1)
        case .village: return SKColor(red: 0.55, green: 0.42, blue: 0.28, alpha: 1)
        case .castle:  return SKColor(red: 0.45, green: 0.45, blue: 0.48, alpha: 1)
        }
    }

    var stripeColor: SKColor {
        groundColor.blended(towardBlack: 0.25)
    }
}

private extension SKColor {
    func blended(towardBlack amount: CGFloat) -> SKColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        let k = 1 - amount
        return SKColor(red: r * k, green: g * k, blue: b * k, alpha: a)
    }
}
