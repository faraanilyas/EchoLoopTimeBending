import SpriteKit

enum ActionType {
    case move(direction: CGVector)
    case interact
    case jump
    case idle
}

struct RecordedAction {
    let timestamp: TimeInterval
    let position: CGPoint
    let actionType: ActionType
}

struct RecordedTimeline {
    let actions: [RecordedAction]
    let duration: TimeInterval
}

final class ActionRecorder {
    
    private var actions: [RecordedAction] = []
    private var startTime: TimeInterval = 0
    private var isRecording = false
    
    var currentTimeline: RecordedTimeline? {
        guard !actions.isEmpty else { return nil }
        let duration = actions.last?.timestamp ?? 0
        return RecordedTimeline(actions: actions, duration: duration)
    }
    
    func startRecording(at time: TimeInterval) {
        actions.removeAll()
        startTime = time
        isRecording = true
    }
    
    func stopRecording() -> RecordedTimeline? {
        isRecording = false
        return currentTimeline
    }
    
    func recordAction(type: ActionType, position: CGPoint, at time: TimeInterval) {
        guard isRecording else { return }
        let relativeTime = time - startTime
        let action = RecordedAction(timestamp: relativeTime, position: position, actionType: type)
        actions.append(action)
    }
    
    func reset() {
        actions.removeAll()
        startTime = 0
        isRecording = false
    }
}
