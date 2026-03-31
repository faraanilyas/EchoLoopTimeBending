import SpriteKit

final class EchoGhost: SKSpriteNode {
    
    private let timeline: RecordedTimeline
    private let ghostIndex: Int
    private var currentActionIndex = 0
    
    var isInteracting = false
    
    init(timeline: RecordedTimeline, index: Int) {
        self.timeline = timeline
        self.ghostIndex = index
        
        let size = CGSize(width: 40, height: 60)
        let hue = CGFloat(index) * 0.15
        let color = UIColor(hue: hue, saturation: 0.5, brightness: 0.8, alpha: 1.0)
        
        super.init(texture: nil, color: color, size: size)
        
        alpha = 0.5
        setupPhysics()
        setupTrailEffect()
        
        if let firstAction = timeline.actions.first {
            position = firstAction.position
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.ghost
        physicsBody?.contactTestBitMask = PhysicsCategory.button | PhysicsCategory.enemy
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.isDynamic = false
    }
    
    private func setupTrailEffect() {
        let trailEmitter = SKEmitterNode()
        trailEmitter.particleBirthRate = 20
        trailEmitter.particleLifetime = 0.5
        trailEmitter.particleSize = CGSize(width: 8, height: 8)
        trailEmitter.particleColor = color
        trailEmitter.particleColorBlendFactor = 1.0
        trailEmitter.particleAlpha = 0.3
        trailEmitter.particleAlphaSpeed = -0.6
        trailEmitter.particleSpeed = 0
        trailEmitter.emissionAngle = .pi
        trailEmitter.zPosition = -1
        trailEmitter.targetNode = parent
        addChild(trailEmitter)
    }
    
    func updatePosition(at time: TimeInterval) {
        guard !timeline.actions.isEmpty else { return }
        
        isInteracting = false
        
        var targetAction: RecordedAction?
        var nextAction: RecordedAction?
        
        for (index, action) in timeline.actions.enumerated() {
            if action.timestamp <= time {
                targetAction = action
                if index + 1 < timeline.actions.count {
                    nextAction = timeline.actions[index + 1]
                }
            } else {
                break
            }
        }
        
        guard let current = targetAction else { return }
        
        if case .interact = current.actionType {
            if abs(current.timestamp - time) < 0.1 {
                isInteracting = true
            }
        }
        
        if let next = nextAction, next.timestamp > time {
            let progress = (time - current.timestamp) / (next.timestamp - current.timestamp)
            let clampedProgress = max(0, min(1, progress))
            let x = current.position.x + (next.position.x - current.position.x) * clampedProgress
            let y = current.position.y + (next.position.y - current.position.y) * clampedProgress
            position = CGPoint(x: x, y: y)
        } else {
            position = current.position
        }
    }
    
    func reset() {
        currentActionIndex = 0
        if let firstAction = timeline.actions.first {
            position = firstAction.position
        }
        isInteracting = false
    }
}
