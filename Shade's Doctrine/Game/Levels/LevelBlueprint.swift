import CoreGraphics

struct LevelBlueprint: Sendable {
    let id: Int
    let title: String
    let rows: [String]
}

struct ParsedLevel: Sendable {
    let playerStart: CGPoint
    let exitPoint: CGPoint?
    let lightCenters: [CGPoint]
    let wallRects: [CGRect]
    let pillarRects: [CGRect]
    let ledgeRects: [CGRect]
    let guardSpawns: [CGPoint]
}

enum AsciiLevelParser {
    static func parse(
        blueprint: LevelBlueprint,
        origin: CGPoint = CGPoint(x: 24, y: 215),
        tileSize: CGSize = CGSize(width: 31.6, height: 48)
    ) -> ParsedLevel {
        var playerStart = CGPoint(x: 84, y: 265)
        var exitPoint: CGPoint?
        var lightCenters: [CGPoint] = []
        var wallRects: [CGRect] = []
        var pillarRects: [CGRect] = []
        var ledgeRects: [CGRect] = []
        var guardSpawns: [CGPoint] = []

        let rowCount = blueprint.rows.count
        for (rowIndex, line) in blueprint.rows.enumerated() {
            // SpriteKit-Y läuft von unten nach oben
            let flippedRow = rowCount - 1 - rowIndex
            for (colIndex, ch) in line.enumerated() {
                let rect = CGRect(
                    x: origin.x + CGFloat(colIndex) * tileSize.width,
                    y: origin.y + CGFloat(flippedRow) * tileSize.height,
                    width: tileSize.width,
                    height: tileSize.height
                )
                let center = CGPoint(x: rect.midX, y: rect.midY)

                switch ch {
                case "#", "H": wallRects.append(rect)
                case "S": playerStart = center
                case "E": exitPoint = center
                case "L": lightCenters.append(center)
                case "P", "B": pillarRects.append(rect.insetBy(dx: 4, dy: 4))
                case "D": ledgeRects.append(rect)
                case "G": guardSpawns.append(center)
                default: break
                }
            }
        }

        return ParsedLevel(
            playerStart: playerStart,
            exitPoint: exitPoint,
            lightCenters: lightCenters,
            wallRects: wallRects,
            pillarRects: pillarRects,
            ledgeRects: ledgeRects,
            guardSpawns: guardSpawns
        )
    }
}
