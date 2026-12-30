import GameplayKit

final class GuardMap {
    private let graph: GKGridGraph<GKGridGraphNode>
    private let origin: CGPoint
    private let tile: CGSize

    init(
        level: ParsedLevel,
        origin: CGPoint,
        tile: CGSize,
        columns: Int,
        rows: Int
    ) {
        self.origin = origin
        self.tile = tile
        graph = GKGridGraph(
            fromGridStartingAt: .zero,
            width: Int32(columns),
            height: Int32(rows),
            diagonalsAllowed: false
        )
        let blocked = level.wallRects + level.pillarRects + level.ledgeRects
        graph.remove(
            blocked.compactMap { node(CGPoint(x: $0.midX, y: $0.midY)) }
        )
    }

    func node(_ point: CGPoint) -> GKGridGraphNode? {
        let x = floor((point.x - origin.x) / tile.width)
        let y = floor((point.y - origin.y) / tile.height)
        return graph.node(atGridPosition: SIMD2(Int32(x), Int32(y)))
    }

    func center(_ node: GKGridGraphNode) -> CGPoint {
        CGPoint(
            x: origin.x + (CGFloat(node.gridPosition.x) + 0.5) * tile.width,
            y: origin.y + (CGFloat(node.gridPosition.y) + 0.5) * tile.height
        )
    }

    func route(from start: GKGridGraphNode, to end: GKGridGraphNode)
        -> [CGPoint]
    {
        graph.findPath(from: start, to: end).compactMap {
            ($0 as? GKGridGraphNode).map(center)
        }
    }
}
