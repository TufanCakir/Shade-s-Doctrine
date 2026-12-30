import SpriteKit
import UIKit

enum CharacterArt {
    private static func resolveTexture(named name: String) -> SKTexture? {
        #if canImport(UIKit)
            if let image = UIImage(named: name) {
                let tex = SKTexture(image: image)
                tex.filteringMode = .nearest
                return tex
            }
        #endif
        return nil
    }

    static func makeSprite(
        baseName: String,
        targetHeight: CGFloat,
        anchorY: CGFloat
    ) -> SKSpriteNode? {
        let candidates = [
            "\(baseName)_idle",
            baseName,
            baseName.capitalized,
            "\(baseName)_0",
            "\(baseName)_walk_0",
        ]

        guard
            let found = candidates.compactMap({ name -> (String, SKTexture)? in
                guard let tex = resolveTexture(named: name) else { return nil }
                return (name, tex)
            }).first
        else {
            #if DEBUG
                print(
                    "⚠️ [SpriteKit] Kein Bild gefunden für '\(baseName)' (geprüft: \(candidates.joined(separator: ", ")))"
                )
            #endif
            return nil
        }

        #if DEBUG
            print(
                "✅ [SpriteKit] Geladen für '\(baseName)': \(found.0) (\(found.1.size()))"
            )
        #endif

        let sprite = SKSpriteNode(texture: found.1)
        sprite.anchorPoint = CGPoint(x: 0.5, y: anchorY)

        let texSize = found.1.size()
        let aspect = texSize.height > 0 ? texSize.width / texSize.height : 1.0
        sprite.size = CGSize(width: targetHeight * aspect, height: targetHeight)
        sprite.zPosition = 2

        let walkFrames = (0..<6).compactMap { idx -> SKTexture? in
            resolveTexture(named: "\(baseName)_walk_\(idx)")
        }
        if walkFrames.count >= 2 {
            let anim = SKAction.repeatForever(
                SKAction.animate(
                    with: walkFrames,
                    timePerFrame: 0.12,
                    resize: false,
                    restore: true
                )
            )
            sprite.run(anim, withKey: "walk")
        } else if let sheet = resolveTexture(named: "\(baseName)_sheet") {
            let columns = 4
            let frameWidth = 1.0 / CGFloat(columns)
            let sliced = (0..<columns).map { i in
                SKTexture(
                    rect: CGRect(
                        x: CGFloat(i) * frameWidth,
                        y: 0,
                        width: frameWidth,
                        height: 1
                    ),
                    in: sheet
                )
            }
            let anim = SKAction.repeatForever(
                SKAction.animate(
                    with: sliced,
                    timePerFrame: 0.12,
                    resize: false,
                    restore: true
                )
            )
            sprite.run(anim, withKey: "walk")
        }

        return sprite
    }
}
