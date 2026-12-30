import SpriteKit
import UIKit

enum CityLayer {
    static func make(
        blueprint: LevelBlueprint,
        accent: UIColor,
        gridOrigin: CGPoint,
        tileSize: CGSize
    ) -> SKNode {
        let layer = SKNode()
        var cache: [String: SKTexture] = [:]
        for (row, line) in blueprint.rows.reversed().enumerated() {
            for (column, symbol) in line.enumerated() {
                let center = CGPoint(
                    x: gridOrigin.x + (CGFloat(column) + 0.5) * tileSize.width,
                    y: gridOrigin.y + (CGFloat(row) + 0.5) * tileSize.height
                )
                let position = CityArt.project(center)
                let variant = (row * 7 + column * 3) % 4
                func place(_ kind: Character, depth: CGFloat) -> SKSpriteNode {
                    let key = String(kind) + String(variant)
                    let texture =
                        cache[key]
                        ?? CityArt.texture(
                            kind,
                            variant: variant,
                            accent: accent
                        )
                    cache[key] = texture
                    let node = SKSpriteNode(texture: texture)
                    node.anchorPoint = CGPoint(x: 0.5, y: 1.0 / 6)
                    node.position = position
                    node.zPosition = depth
                    layer.addChild(node)
                    return node
                }
                _ = place(".", depth: -10)
                if "HPBL".contains(symbol) {
                    let shadow = SKShapeNode(
                        ellipseOf: CGSize(
                            width: symbol == "H" ? 82 : 40,
                            height: symbol == "H" ? 35 : 17
                        )
                    )
                    shadow.position = CGPoint(
                        x: position.x - 9,
                        y: position.y - 3
                    )
                    shadow.fillColor = UIColor.black.withAlphaComponent(0.28)
                    shadow.strokeColor = .clear
                    shadow.zPosition = -6
                    layer.addChild(shadow)
                }
                if "#HPBLDE".contains(symbol) {
                    _ = place(
                        symbol,
                        depth: symbol == "D" ? -9 : 2000 - position.y
                    )
                }
                if symbol == "L" || symbol == "E" {
                    let glow = SKShapeNode(
                        ellipseOf: CGSize(width: 104, height: 52)
                    )
                    glow.position = position
                    glow.zPosition = -7
                    glow.fillColor = (symbol == "L" ? UIColor.orange : accent)
                        .withAlphaComponent(0.25)
                    glow.strokeColor = glow.fillColor
                    glow.glowWidth = 9
                    layer.addChild(glow)
                }
            }
        }
        return layer
    }
}
