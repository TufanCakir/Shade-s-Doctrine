import GameplayKit

private final class Patrol: GKState {}
private final class Suspicion: GKState {}
private final class Pursuit: GKState {}
private final class Search: GKState {}
private final class ReturnHome: GKState {}
private final class Attack: GKState {}
private final class Defeated: GKState {}

final class GuardBrain {
    private let machine = GKStateMachine(states: [
        Patrol(), Suspicion(), Pursuit(), Search(), ReturnHome(), Attack(),
        Defeated(),
    ])
    private let home: CGPoint
    private let patrolEnd: CGPoint
    private var outbound = true
    private var lastSeen: CGPoint
    private var elapsed: CGFloat = 0
    private var destination: GKGridGraphNode?
    private var path: [CGPoint] = []
    private(set) var angle: CGFloat = 0
    var alerted: Bool {
        machine.currentState is Pursuit || machine.currentState is Attack
    }
    var attacking: Bool { machine.currentState is Attack }

    init(home: CGPoint, map: GuardMap, tile: CGSize) {
        self.home = home
        lastSeen = home
        var end = home
        for direction in [1, -1] {
            for step in 1...2 {
                let point = CGPoint(
                    x: home.x + CGFloat(direction * step) * tile.width,
                    y: home.y
                )
                guard map.node(point) != nil else { break }
                end = point
            }
            if end != home { break }
        }
        patrolEnd = end
        machine.enter(Patrol.self)
    }

    private func enter(_ type: GKState.Type) {
        guard let current = machine.currentState,
            Swift.type(of: current) != type
        else { return }
        if machine.enter(type) { elapsed = 0 }
    }

    func investigateHit(from player: CGPoint, at position: CGPoint) {
        lastSeen = player
        angle = atan2(player.y - position.y, player.x - position.x)
        enter(Pursuit.self)
    }

    func defeat() { enter(Defeated.self) }

    func velocity(
        at point: CGPoint,
        player: CGPoint,
        visible: Bool,
        lit: Bool,
        delta: CGFloat,
        map: GuardMap
    ) -> CGVector {
        guard !(machine.currentState is Defeated) else { return .zero }
        elapsed += delta
        let distance = hypot(player.x - point.x, player.y - point.y)
        if visible {
            lastSeen = player
            if !alerted && !(machine.currentState is Suspicion)
                && !(machine.currentState is Search)
            {
                enter(Suspicion.self)
            }
            if machine.currentState is Suspicion
                && elapsed < (lit ? 0.12 : 0.45)
            {
                angle = atan2(player.y - point.y, player.x - point.x)
                return .zero
            }
            if distance < 24 {
                enter(Attack.self)
                return .zero
            }
            enter(Pursuit.self)
        } else if alerted || machine.currentState is Suspicion {
            enter(Search.self)
        }

        let target: CGPoint
        switch machine.currentState {
        case is Patrol:
            target = outbound ? patrolEnd : home
            if hypot(target.x - point.x, target.y - point.y) < 2 {
                outbound.toggle()
            }
        case is ReturnHome:
            target = home
            if hypot(home.x - point.x, home.y - point.y) < 2 {
                outbound = true
                enter(Patrol.self)
            }
        case is Search:
            target = lastSeen
            if elapsed > 4 { enter(ReturnHome.self) }
            if hypot(point.x - target.x, point.y - target.y) < 4 {
                angle += delta * 2
                return .zero
            }
        default:
            target = lastSeen
        }

        guard let start = map.node(point), let end = map.node(target) else {
            return .zero
        }
        // Keep the current waypoint until its center is reached, even after crossing a tile edge.
        if destination !== end {
            destination = end
            path = map.route(from: start, to: end)
            if path.count > 1 { path.removeFirst() }
        }
        if start !== end && path.isEmpty { return .zero }
        while let next = path.first,
            hypot(next.x - point.x, next.y - point.y) < 2
        {
            path.removeFirst()
        }
        let next = path.first ?? target
        let dx = next.x - point.x
        let dy = next.y - point.y
        let length = hypot(dx, dy)
        guard length > 1 else { return .zero }
        angle = atan2(dy, dx)
        let speed = min(alerted ? 105 : 52, length / max(delta, 0.001))
        return CGVector(dx: dx / length * speed, dy: dy / length * speed)
    }
}
