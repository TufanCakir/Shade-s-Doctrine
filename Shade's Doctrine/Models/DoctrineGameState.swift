import Observation

@Observable
final class DoctrineGameState {
    var health = 100
    var stamina = 100
    var inLight = false
    var isDetected = false
    var onLedge = false
    var canCounter = false
    var levelCompleted = false
    var actionFeedback: String?

    var statusText: String {
        if health == 0 { return "BESIEGT" }
        if levelCompleted { return "GEFLOHEN" }
        if isDetected { return "ENTDECKT" }
        if onLedge { return "DACHSIMS" }
        return inLight ? "IM LICHT" : "IM SCHATTEN"
    }
}
