import SpriteKit

final class EchoManager {
    
    private var timelines: [RecordedTimeline] = []
    private var ghosts: [EchoGhost] = []
    private weak var scene: SKScene?
    
    var echoCount: Int {
        timelines.count
    }
    
    var hasActiveGhosts: Bool {
        !ghosts.isEmpty
    }
    
    var maxDuration: TimeInterval {
        timelines.map { $0.duration }.max() ?? 0
    }
    
    init(scene: SKScene) {
        self.scene = scene
    }
    
    func addTimeline(_ timeline: RecordedTimeline) {
        timelines.append(timeline)
    }
    
    func spawnGhosts() {
        removeAllGhosts()
        
        for (index, timeline) in timelines.enumerated() {
            let ghost = EchoGhost(timeline: timeline, index: index)
            ghost.alpha = 0.5
            scene?.addChild(ghost)
            ghosts.append(ghost)
        }
    }
    
    func updateGhosts(at time: TimeInterval) {
        for ghost in ghosts {
            ghost.updatePosition(at: time)
        }
    }
    
    func removeAllGhosts() {
        ghosts.forEach { $0.removeFromParent() }
        ghosts.removeAll()
    }
    
    func clearTimelines() {
        timelines.removeAll()
        removeAllGhosts()
    }
    
    func reset() {
        removeAllGhosts()
    }
    
    func getGhostPositions() -> [(id: String, position: CGPoint)] {
        return ghosts.enumerated().map { (index, ghost) in
            ("ghost_\(index)", ghost.position)
        }
    }
}
