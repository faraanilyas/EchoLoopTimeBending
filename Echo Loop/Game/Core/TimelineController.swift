import Foundation

protocol TimelineControllerDelegate: AnyObject {
    func timelineDidUpdate(currentTime: TimeInterval)
    func timelineDidComplete()
}

final class TimelineController {
    
    weak var delegate: TimelineControllerDelegate?
    
    private(set) var currentTime: TimeInterval = 0
    private(set) var isRecording = false
    private(set) var isPlayback = false
    
    private var startTime: TimeInterval = 0
    private var maxDuration: TimeInterval = 0
    
    func startRecording(at time: TimeInterval) {
        reset()
        startTime = time
        isRecording = true
        isPlayback = false
    }
    
    func stopRecording() {
        isRecording = false
        maxDuration = currentTime
    }
    
    func startPlayback(duration: TimeInterval, at time: TimeInterval) {
        reset()
        startTime = time
        maxDuration = duration
        isPlayback = true
        isRecording = false
    }
    
    func update(at time: TimeInterval) {
        guard isRecording || isPlayback else { return }
        
        currentTime = time - startTime
        delegate?.timelineDidUpdate(currentTime: currentTime)
        
        if isPlayback && currentTime >= maxDuration {
            isPlayback = false
            delegate?.timelineDidComplete()
        }
    }
    
    func reset() {
        currentTime = 0
        startTime = 0
        isRecording = false
        isPlayback = false
    }
    
    func pause() {
        isRecording = false
        isPlayback = false
    }
}
