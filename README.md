# Slimejump

A 2D endless side-scrolling iPhone game set in medieval times. A slime runs along the ground and jumps on tap to dodge obstacles, passing through dungeons, forests, villages and castles.

- **Engine:** SpriteKit + Swift (SwiftUI app shell)
- **Devices:** iPhone only, landscape only
- **Minimum iOS:** 18.0

## Quick start

1. Clone the repo and open `Slimejump.xcodeproj` in Xcode.
2. Select the **Slimejump** target, open **Signing & Capabilities**, and pick your team.
3. Plug in your iPhone, pick it as the run destination, and press **Cmd+R**.

The full walkthrough is in [docs/SETUP.md](docs/SETUP.md).

## Project layout

```
Slimejump/
  App/        SwiftUI entry point and the view that hosts the game
  Scenes/     SpriteKit scenes (GameScene, later menus and game over)
  Entities/   Game objects: the slime, obstacles, pickups
  World/      Biomes, tuning constants (GameConfig), physics categories
  Assets.xcassets  App icon, colors, and sprite art
```

The Xcode project uses **folder-synced groups**: any file you add inside the `Slimejump/` folder is picked up automatically, without editing `project.pbxproj`. That keeps merge conflicts between the two of us rare.

Gameplay tuning (gravity, jump strength, run speed) lives in `Slimejump/World/GameConfig.swift`.
