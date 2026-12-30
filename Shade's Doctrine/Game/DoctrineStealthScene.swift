import SpriteKit
import SwiftUI

final class DoctrineStealthScene: SKScene {
    private let theme: DoctrineTheme
    private let state: DoctrineGameState
    private let blueprint: LevelBlueprint

    private let gridOrigin = CGPoint(x: 24, y: 215)
    private let tileSize = CGSize(width: 40, height: 40)
    private let lightRadius: CGFloat = 46

    private var parsedLevel: ParsedLevel?
    private var guardMap: GuardMap?
    private var brains: [GuardBrain] = []
    private var ledgeRects: [CGRect] = []
    private var exitPoint: CGPoint?
    private var levelCompleted = false

    private let followCamera = SKCameraNode()
    private let playerArt = SKNode()
    private var guardArt: [SKNode] = []
    private var healthBars: [SKSpriteNode] = []
    private let playerOverlay = SKSpriteNode()
    private var hitPoints: [Int] = []
    private var attackTimers: [CGFloat] = []
    private var cooldown: CGFloat = 0
    private var stamina: CGFloat = 100

    private let playerNode = SKNode()
    private var playerSprite: SKSpriteNode?
    private let playerShadow = SKShapeNode(
        ellipseOf: CGSize(width: 30, height: 11)
    )

    private var guardNodes: [SKNode] = []
    private var guardSprites: [SKSpriteNode?] = []
    private var guardShadows: [SKShapeNode] = []
    private var guardCones: [SKShapeNode] = []
    private var guardAliveStates: [Bool] = []
    private var guardPatrolAnchors: [CGPoint] = []

    private var lastUpdate: TimeInterval = 0

    init(
        size: CGSize,
        theme: DoctrineTheme,
        state: DoctrineGameState,
        blueprint: LevelBlueprint = courtyardBlueprint
    ) {
        self.theme = theme
        self.state = state
        self.blueprint = blueprint
        super.init(size: size)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        removeAllChildren()
        addChild(followCamera)
        camera = followCamera
        followCamera.setScale(0.9)
        playerOverlay.zPosition = 3000
        addChild(playerOverlay)
        guardArt.removeAll()
        healthBars.removeAll()
        playerArt.removeAllChildren()
        addChild(playerArt)

        let parsed = AsciiLevelParser.parse(
            blueprint: blueprint,
            origin: gridOrigin,
            tileSize: tileSize
        )
        parsedLevel = parsed
        guardMap = GuardMap(
            level: parsed,
            origin: gridOrigin,
            tile: tileSize,
            columns: blueprint.rows.first?.count ?? 0,
            rows: blueprint.rows.count
        )
        physicsWorld.gravity = .zero
        ledgeRects = parsed.ledgeRects
        exitPoint = parsed.exitPoint

        setupRoom(parsed: parsed)
        setupCharacters(parsed: parsed)
        resetScene()
    }

    private func setupRoom(parsed: ParsedLevel) {
        backgroundColor = UIColor(theme.background)

        DoctrinePhysics.installBarriers(
            in: self,
            parsed: parsed,
            blueprint: blueprint,
            gridOrigin: gridOrigin,
            tileSize: tileSize
        )
        addChild(
            CityLayer.make(
                blueprint: blueprint,
                accent: UIColor(theme.accent),
                gridOrigin: gridOrigin,
                tileSize: tileSize
            )
        )
    }

    private func setupCharacters(parsed: ParsedLevel) {
        playerShadow.removeFromParent()
        playerShadow.fillColor = UIColor.black.withAlphaComponent(0.55)
        playerShadow.strokeColor = .clear
        playerShadow.zPosition = 2.5
        addChild(playerShadow)

        playerNode.removeAllChildren()
        if let sprite = CharacterArt.makeSprite(
            baseName: "kaelen",
            targetHeight: 54,
            anchorY: 0.12
        ) {
            playerOverlay.anchorPoint = sprite.anchorPoint
            playerOverlay.size = sprite.size
            playerSprite = sprite
            playerArt.addChild(sprite)
        } else {
            playerSprite = nil
            let cape = SKShapeNode(
                rectOf: CGSize(width: 24, height: 34),
                cornerRadius: 4
            )
            cape.fillColor = UIColor(white: 0.16, alpha: 1.0)
            cape.position = CGPoint(x: 0, y: 14)

            let sash = SKShapeNode(rectOf: CGSize(width: 26, height: 5))
            sash.fillColor = UIColor(theme.accent)
            sash.strokeColor = .clear
            sash.position = CGPoint(x: 0, y: 10)

            let hood = SKShapeNode(circleOfRadius: 8.5)
            hood.fillColor = UIColor(white: 0.08, alpha: 1.0)
            hood.strokeColor = UIColor(theme.accent).withAlphaComponent(0.45)
            hood.position = CGPoint(x: 0, y: 34)

            playerArt.addChild(cape)
            playerArt.addChild(sash)
            playerArt.addChild(hood)
        }
        if playerNode.parent == nil {
            addChild(playerNode)
        }

        guardNodes.forEach { $0.removeFromParent() }
        guardShadows.forEach { $0.removeFromParent() }
        guardNodes.removeAll()
        guardSprites.removeAll()
        guardShadows.removeAll()
        guardCones.removeAll()
        guardAliveStates.removeAll()
        guardPatrolAnchors.removeAll()

        let spawns =
            parsed.guardSpawns.isEmpty
            ? [CGPoint(x: 240, y: 480)] : parsed.guardSpawns

        for spawn in spawns {
            let shadow = SKShapeNode(ellipseOf: CGSize(width: 34, height: 12))
            shadow.fillColor = UIColor.black.withAlphaComponent(0.55)
            shadow.strokeColor = .clear
            shadow.zPosition = 2.5
            addChild(shadow)

            let art = SKNode()
            guardArt.append(art)
            addChild(art)
            let backing = SKSpriteNode(
                color: .black,
                size: CGSize(width: 36, height: 5)
            )
            backing.position.y = 58
            backing.zPosition = 5
            let bar = SKSpriteNode(
                color: .systemRed,
                size: CGSize(width: 34, height: 3)
            )
            bar.anchorPoint.x = 0
            bar.position.x = -17
            bar.zPosition = 1
            backing.addChild(bar)
            art.addChild(backing)
            healthBars.append(bar)

            let gNode = SKNode()
            gNode.position = spawn

            let conePath = CGMutablePath()
            conePath.move(to: .zero)
            conePath.addLine(to: CGPoint(x: 115, y: 38))
            conePath.addLine(to: CGPoint(x: 115, y: -38))
            conePath.closeSubpath()

            let cone = SKShapeNode(path: conePath)
            cone.fillColor = UIColor(theme.accent).withAlphaComponent(0.18)
            cone.strokeColor = UIColor(theme.accent).withAlphaComponent(0.4)
            cone.position = .zero
            cone.zPosition = -1
            let projection = SKNode()
            projection.setScale(1.13137)
            projection.yScale *= 0.5
            projection.zPosition = -5
            projection.addChild(cone)
            addChild(projection)

            let sprite = CharacterArt.makeSprite(
                baseName: "guard",
                targetHeight: 58,
                anchorY: 0.12
            )
            if let sprite {
                art.addChild(sprite)
            } else {
                let armor = SKShapeNode(
                    rectOf: CGSize(width: 28, height: 38),
                    cornerRadius: 3
                )
                armor.fillColor = UIColor(white: 0.28, alpha: 1.0)
                armor.strokeColor = UIColor(theme.accent).withAlphaComponent(
                    0.5
                )
                armor.position = CGPoint(x: 0, y: 16)

                let helm = SKShapeNode(circleOfRadius: 8.5)
                helm.fillColor = UIColor(theme.accent).withAlphaComponent(0.85)
                helm.strokeColor = .clear
                helm.position = CGPoint(x: 0, y: 39)

                art.addChild(armor)
                art.addChild(helm)
            }

            addChild(gNode)
            guardNodes.append(gNode)
            guardSprites.append(sprite)
            guardShadows.append(shadow)
            guardCones.append(cone)
            guardAliveStates.append(true)
            guardPatrolAnchors.append(spawn)
        }
    }

    private var joystickVector: CGPoint = .zero

    func setJoystickInput(_ vector: CGPoint) {
        let deadzone: CGFloat = 0.12
        joystickVector = hypot(vector.x, vector.y) < deadzone ? .zero : vector
    }

    private func clearSight(from start: CGPoint, to end: CGPoint) -> Bool {
        guard start != end else { return true }
        var blocked = false
        physicsWorld.enumerateBodies(alongRayStart: start, end: end) {
            body,
            _,
            _,
            stop in
            if body.categoryBitMask & DoctrinePhysics.obstacle != 0 {
                blocked = true
                stop.pointee = true
            }
        }
        return !blocked
    }

    private func target(counter: Bool) -> Int? {
        let point = playerNode.position
        guard !levelCompleted, state.health > 0, cooldown <= 0, stamina >= 20,
            !ledgeRects.contains(where: { $0.contains(point) })
        else { return nil }
        var best: Int?
        var range: CGFloat = counter ? 24 : 52
        for i in guardNodes.indices where guardAliveStates[i] {
            let origin = guardNodes[i].position
            let distance = hypot(point.x - origin.x, point.y - origin.y)
            guard distance < range, !counter || brains[i].attacking,
                clearSight(from: origin, to: point)
            else { continue }
            range = distance
            best = i
        }
        return best
    }

    func attack() { strike(counter: false) }
    func triggerCounter() { strike(counter: true) }

    private func strike(counter: Bool) {
        guard let i = target(counter: counter) else { return }
        stamina -= 20
        state.stamina = Int(stamina)
        cooldown = 0.35
        state.canCounter = false
        hitPoints[i] = max(0, hitPoints[i] - (counter ? 60 : 25))
        healthBars[i].xScale = CGFloat(hitPoints[i]) / 60
        let flash = SKShapeNode(ellipseOf: CGSize(width: 44, height: 4))
        flash.fillColor = .white
        flash.zRotation = .pi / 4
        flash.position.y = 25
        flash.zPosition = 4
        guardArt[i].addChild(flash)
        flash.run(
            .sequence([.fadeOut(withDuration: 0.18), .removeFromParent()])
        )
        guard hitPoints[i] == 0 else {
            brains[i].investigateHit(
                from: playerNode.position,
                at: guardNodes[i].position
            )
            return
        }
        guardAliveStates[i] = false
        brains[i].defeat()
        guardNodes[i].physicsBody = nil
        guardCones[i].isHidden = true
        healthBars[i].parent?.isHidden = true
        guardArt[i].run(
            .group([
                .rotate(toAngle: .pi / 2, duration: 0.2),
                .fadeAlpha(to: 0.45, duration: 0.4),
            ])
        )
    }

    func resetScene() {
        guard let parsedLevel, let guardMap else { return }
        levelCompleted = false
        state.health = 100
        state.stamina = 100
        stamina = 100
        cooldown = 0
        state.canCounter = false
        playerArt.removeAllActions()
        playerArt.alpha = 1
        hitPoints = Array(repeating: 60, count: guardNodes.count)
        attackTimers = Array(repeating: 0, count: guardNodes.count)
        joystickVector = .zero
        lastUpdate = 0
        playerNode.position = parsedLevel.playerStart
        playerNode.physicsBody = DoctrinePhysics.character(isGuard: false)
        playerNode.zPosition = 5
        playerShadow.position = playerNode.position
        state.actionFeedback = nil
        state.levelCompleted = false
        state.isDetected = false
        removeAction(forKey: "feedback")
        brains = guardPatrolAnchors.map {
            GuardBrain(home: $0, map: guardMap, tile: tileSize)
        }
        for i in guardNodes.indices {
            guardArt[i].removeAllActions()
            guardArt[i].zRotation = 0
            guardArt[i].alpha = 1
            healthBars[i].parent?.isHidden = false
            healthBars[i].xScale = 1
            guardNodes[i].removeAllActions()
            guardNodes[i].zRotation = 0
            guardNodes[i].zPosition = 4
            guardNodes[i].position = guardPatrolAnchors[i]
            guardNodes[i].physicsBody = DoctrinePhysics.character(isGuard: true)
            guardShadows[i].position = guardNodes[i].position
            guardAliveStates[i] = true
            guardCones[i].isHidden = false
            guardCones[i].zRotation = .pi / 4
        }
        syncArtwork()
    }

    override func update(_ currentTime: TimeInterval) {
        guard !levelCompleted, state.health > 0, let guardMap else { return }
        let delta =
            lastUpdate == 0 ? 0 : min(max(currentTime - lastUpdate, 0), 0.05)
        lastUpdate = currentTime
        cooldown = max(0, cooldown - delta)
        if cooldown == 0 {
            stamina = min(100, stamina + delta * 23)
            if state.stamina != Int(stamina) { state.stamina = Int(stamina) }
        }
        // Invert the projection, preserving joystick magnitude in world space.
        let x = joystickVector.x + 2 * joystickVector.y
        let y = 2 * joystickVector.y - joystickVector.x
        let speed =
            125 * hypot(joystickVector.x, joystickVector.y)
            / max(0.001, hypot(x, y))
        playerNode.physicsBody?.velocity = CGVector(
            dx: x * speed,
            dy: y * speed
        )
        playerSprite?.isPaused = joystickVector == .zero
        if joystickVector.x != 0, let playerSprite {
            playerSprite.xScale =
                abs(playerSprite.xScale) * (joystickVector.x < 0 ? -1 : 1)
        }

        let point = playerNode.position
        state.onLedge = ledgeRects.contains { $0.contains(point) }
        state.inLight =
            parsedLevel?.lightCenters.contains {
                hypot(point.x - $0.x, point.y - $0.y) <= lightRadius
            } ?? false
        var detected = false
        for i in guardNodes.indices where guardAliveStates[i] {
            let origin = guardNodes[i].position
            let brain = brains[i]
            let dx = point.x - origin.x
            let dy = point.y - origin.y
            // Project the player onto the guard's forward and lateral axes.
            let forward = dx * cos(brain.angle) + dy * sin(brain.angle)
            let lateral = abs(dy * cos(brain.angle) - dx * sin(brain.angle))
            let inCone =
                forward > 0 && forward <= 115 && lateral <= forward * 38 / 115
            let visible =
                !state.onLedge && (inCone || hypot(dx, dy) < 24)
                && clearSight(from: origin, to: point)
            guardNodes[i].physicsBody?.velocity = brain.velocity(
                at: origin,
                player: point,
                visible: visible,
                lit: state.inLight,
                delta: delta,
                map: guardMap
            )
            guardCones[i].zRotation = brain.angle + .pi / 4
            if let sprite = guardSprites[i] {
                sprite.xScale =
                    abs(sprite.xScale) * (cos(brain.angle) < 0 ? -1 : 1)
            }
            detected = detected || brain.alerted
            if brain.attacking {
                attackTimers[i] += delta
                if attackTimers[i] >= 1.2 {
                    attackTimers[i] = 0
                    state.health = max(0, state.health - 15)
                    playerArt.run(
                        .sequence([
                            .fadeAlpha(to: 0.3, duration: 0.08),
                            .fadeIn(withDuration: 0.2),
                        ])
                    )
                }
            } else {
                attackTimers[i] = 0
            }
        }
        state.isDetected = detected
        state.canCounter = target(counter: true) != nil
        if state.health == 0 {
            playerNode.physicsBody?.velocity = .zero
            for node in guardNodes { node.physicsBody?.velocity = .zero }
            return
        }
        if let exitPoint,
            hypot(point.x - exitPoint.x, point.y - exitPoint.y) < 22
                && !detected
        {
            levelCompleted = true
            state.levelCompleted = true
            state.canCounter = false
            playerNode.physicsBody?.velocity = .zero
            for node in guardNodes { node.physicsBody?.velocity = .zero }
        }
    }

    override func didSimulatePhysics() {
        syncArtwork()
    }

    private func syncArtwork() {
        let player = CityArt.project(playerNode.position)
        playerArt.position = player
        playerArt.zPosition = 2000 - player.y
        playerShadow.position = player
        // Look farther into town near the southern perimeter.
        let southEdge = CityArt.project(gridOrigin).y
        let lift = max(32, min(115, southEdge + 250 - player.y))
        followCamera.position = CGPoint(x: player.x, y: player.y + lift)
        // A faint copy of the same animation frame keeps occluded pixels visible
        // without changing the opacity of entire buildings at tile boundaries.
        playerOverlay.isHidden = playerSprite == nil
        if let playerSprite {
            playerOverlay.position = player
            playerOverlay.texture = playerSprite.texture
            playerOverlay.xScale = playerSprite.xScale
            playerOverlay.alpha = 0.42 * playerArt.alpha
        }
        for i in guardNodes.indices {
            let position = CityArt.project(guardNodes[i].position)
            guardArt[i].position = position
            guardArt[i].zPosition = 2000 - position.y
            guardShadows[i].position = position
            guardCones[i].parent?.position = position
        }
    }
}
