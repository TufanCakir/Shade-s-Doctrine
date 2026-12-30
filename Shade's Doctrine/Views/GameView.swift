import SpriteKit
import SwiftUI

struct GameView: View {
    let theme: DoctrineTheme
    var blueprint: LevelBlueprint = courtyardBlueprint

    @State private var gameState = DoctrineGameState()
    @State private var scene: DoctrineStealthScene?

    var body: some View {
        ZStack {
            if scene == nil {
                theme.background.ignoresSafeArea()
                BladeSigil(theme: theme)
                    .frame(width: 96, height: 96)
            }
            if let scene {
                SpriteView(
                    scene: scene,
                    preferredFramesPerSecond: 60,
                    options: [.ignoresSiblingOrder]
                )
                .ignoresSafeArea()
            }

            GameHUD(theme: theme, gameState: gameState, scene: scene)
        }
        .onAppear {
            if scene == nil {
                let gameScene = DoctrineStealthScene(
                    size: CGSize(width: 420, height: 780),
                    theme: theme,
                    state: gameState,
                    blueprint: blueprint
                )
                gameScene.scaleMode = .aspectFill
                scene = gameScene
            }
        }
    }

}

#Preview {
    GameView(theme: .classicEdgy)
}
