import SpriteKit

final class Enemy: SKSpriteNode {
    
    private var waypoints: [CGPoint] = []
    private var currentWaypointIndex = 0
    private let moveSpeed: CGFloat = 80
    private var isDistracted = false
    private var distractionTimer: TimeInterval = 0
    
    private let detectionRange: CGFloat = 150
    private var detectionCone: SKShapeNode?
    
    init(position: CGPoint, waypoints: [CGPoint]) {
        self.waypoints = waypoints.isEmpty ? [position] : waypoints
        
        let size = CGSize(width: 50, height: 50)
        let color = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        
        super.init(texture: nil, color: color, size: size)
        
        self.position = position
        setupPhysics()
        setupDetectionCone()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.enemy
        physicsBody?.contactTestBitMask = PhysicsCategory.player | PhysicsCategory.ghost
        physicsBody?.collisionBitMask = PhysicsCategory.ground | PhysicsCategory.platform
        physicsBody?.allowsRotation = false
        physicsBody?.affectedByGravity = true
    }
    
    private func setupDetectionCone() {
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: detectionRange, y: detectionRange / 2))
        path.addLine(to: CGPoint(x: detectionRange, y: -detectionRange / 2))
        path.closeSubpath()
        
        detectionCone = SKShapeNode(path: path)
        detectionCone?.fillColor = UIColor.red.withAlphaComponent(0.2)
        detectionCone?.strokeColor = UIColor.red.withAlphaComponent(0.5)
        detectionCone?.lineWidth = 1
        detectionCone?.zPosition = -1
        
        if let cone = detectionCone {
            addChild(cone)
        }
    }
    
    func update(deltaTime: TimeInterval) {
        if isDistracted {
            distractionTimer -= deltaTime
            if distractionTimer <= 0 {
                isDistracted = false
                detectionCone?.fillColor = UIColor.red.withAlphaComponent(0.2)
            }
            return
        }
        
        patrol(deltaTime: deltaTime)
    }
    
    private func patrol(deltaTime: TimeInterval) {
        guard waypoints.count > 1 else { return }
        
        let target = waypoints[currentWaypointIndex]
        let direction = CGVector(dx: target.x - position.x, dy: 0)
        let distance = abs(direction.dx)
        
        if distance < 5 {
            currentWaypointIndex = (currentWaypointIndex + 1) % waypoints.count
            flipDirection()
        } else {
            let normalizedDirection = direction.dx > 0 ? 1.0 : -1.0
            position.x += normalizedDirection * moveSpeed * deltaTime
        }
    }
    
    private func flipDirection() {
        let scaleX = xScale > 0 ? -1.0 : 1.0
        run(SKAction.scaleX(to: scaleX, duration: 0.2))
    }
    
    func distract(duration: TimeInterval = 3.0) {
        isDistracted = true
        distractionTimer = duration
        detectionCone?.fillColor = UIColor.yellow.withAlphaComponent(0.2)
    }
    
    func canDetect(playerPosition: CGPoint) -> Bool {
        guard !isDistracted else { return false }
        
        let distance = hypot(playerPosition.x - position.x, playerPosition.y - position.y)
        guard distance <= detectionRange else { return false }
        
        let directionToPlayer = playerPosition.x - position.x
        let facingDirection = xScale > 0 ? 1.0 : -1.0
        
        return (directionToPlayer * facingDirection) > 0
    }
    
    func reset(to startPosition: CGPoint) {
        position = startPosition
        currentWaypointIndex = 0
        isDistracted = false
        distractionTimer = 0
        setScale(1.0)
        detectionCone?.fillColor = UIColor.red.withAlphaComponent(0.2)
    }
}
