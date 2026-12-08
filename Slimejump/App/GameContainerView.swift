import SwiftUI
import SpriteKit

/// Hosts the SpriteKit game scene inside SwiftUI.
struct GameContainerView: View {
    @State private var scene: GameScene = {
        let scene = GameScene(size: GameConfig.sceneSize)
        scene.scaleMode = .aspectFill
        return scene
    }()

    var body: some View {
        SpriteView(scene: scene, debugOptions: debugOptions)
            .ignoresSafeArea()
            .statusBarHidden()
            .persistentSystemOverlays(.hidden)
    }

    private var debugOptions: SpriteView.DebugOptions {
        #if DEBUG
        return [.showsFPS, .showsNodeCount]
        #else
        return []
        #endif
    }
}
