import SpriteKit

enum DoctrinePhysics {
    static let obstacle: UInt32 = 1
    static let actor: UInt32 = 2
    static let ledge: UInt32 = 4

    static func character(isGuard: Bool) -> SKPhysicsBody {
        let body = SKPhysicsBody(circleOfRadius: 9)
        body.categoryBitMask = actor
        body.collisionBitMask = isGuard ? obstacle | ledge : obstacle
        body.affectedByGravity = false
        body.allowsRotation = false
        body.friction = 0
        body.restitution = 0
        body.linearDamping = 0
        body.usesPreciseCollisionDetection = true
        return body
    }

    static func installBarriers(
        in scene: SKScene,
        parsed: ParsedLevel,
        blueprint: LevelBlueprint,
        gridOrigin: CGPoint,
        tileSize: CGSize
    ) {
        let columns = CGFloat(blueprint.rows.first?.count ?? 12)
        let rows = CGFloat(blueprint.rows.count)
        let totalWidth = columns * tileSize.width
        let totalHeight = rows * tileSize.height

        let floor = SKNode()
        scene.addChild(floor)

        func barrier(_ rect: CGRect, category: UInt32) {
            let node = SKNode()
            node.position = CGPoint(x: rect.midX, y: rect.midY)
            let body = SKPhysicsBody(rectangleOf: rect.size)
            body.isDynamic = false
            body.friction = 0
            body.restitution = 0
            body.categoryBitMask = category
            body.collisionBitMask = 0
            node.physicsBody = body
            scene.addChild(node)
        }

        floor.physicsBody = SKPhysicsBody(
            edgeLoopFrom: CGRect(
                origin: gridOrigin,
                size: CGSize(width: totalWidth, height: totalHeight)
            )
        )
        floor.physicsBody?.categoryBitMask = DoctrinePhysics.obstacle
        for rect in parsed.wallRects {
            barrier(rect, category: DoctrinePhysics.obstacle)
        }
        for rect in parsed.pillarRects {
            barrier(rect, category: DoctrinePhysics.obstacle)
        }
        for rect in parsed.ledgeRects {
            barrier(rect, category: DoctrinePhysics.ledge)
        }
    }
}
