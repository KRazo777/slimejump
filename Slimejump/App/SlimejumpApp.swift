import SwiftUI

/// App entry point. The whole app is a single full-screen SpriteKit view.


@main
struct SlimejumpApp: App {
    var body: some Scene {
        WindowGroup {
            GameContainerView()
        }
    }
}
