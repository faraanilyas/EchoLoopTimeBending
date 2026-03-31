import SpriteKit

enum MechanismType {
    case movingPlatform(start: CGPoint, end: CGPoint)
    case laser
    case conveyor(direction: CGFloat)
}

final class Mechanism: SKSpriteNode {
    
    let mechanismId: Int
    let type: MechanismType
    private(set) var isActive = false
    private var connectedButtonIds: [Int] = []
    
    private var startPosition: CGPoint = .zero
    private var endPosition: CGPoint = .zero
    private var movingForward = true
    private let moveSpeed: CGFloat = 100
    
    init(id: Int, type: MechanismType, connectedButtons: [Int]) {
        self.mechanismId = id
        self.type = type
        self.connectedButtonIds = connectedButtons
        
        var size: CGSize
        var color: UIColor
        
        switch type {
        case .movingPlatform(let start, let end):
            size = CGSize(width: 100, height: 20)
            color = UIColor(red: 0.5, green: 0.5, blue: 0.7, alpha: 1.0)
            self.startPosition = start
            self.endPosition = end
        case .laser:
            size = CGSize(width: 10, height: 200)
            color = UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 0.8)
        case .conveyor:
            size = CGSize(width: 150, height: 20)
            color = UIColor(red: 0.6, green: 0.6, blue: 0.3, alpha: 1.0)
        }
        
        super.init(texture: nil, color: color, size: size)
        
        setupPhysics()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        switch type {
        case .movingPlatform:
            physicsBody = SKPhysicsBody(rectangleOf: size)
            physicsBody?.categoryBitMask = PhysicsCategory.platform
            physicsBody?.collisionBitMask = PhysicsCategory.player
            physicsBody?.isDynamic = false
            position = startPosition
        case .laser:
            physicsBody = SKPhysicsBody(rectangleOf: size)
            physicsBody?.categoryBitMask = PhysicsCategory.enemy
            physicsBody?.contactTestBitMask = PhysicsCategory.player
            physicsBody?.collisionBitMask = PhysicsCategory.none
            physicsBody?.isDynamic = false
        case .conveyor:
            physicsBody = SKPhysicsBody(rectangleOf: size)
            physicsBody?.categoryBitMask = PhysicsCategory.platform
            physicsBody?.collisionBitMask = PhysicsCategory.player
            physicsBody?.isDynamic = false
        }
    }
    
    func activate() {
        guard !isActive else { return }
        isActive = true
        
        switch type {
        case .laser:
            alpha = 0.3
        default:
            break
        }
    }
    
    func deactivate() {
        guard isActive else { return }
        isActive = false
        
        switch type {
        case .laser:
            alpha = 1.0
        default:
            break
        }
    }
    
    func update(deltaTime: TimeInterval) {
        switch type {
        case .movingPlatform:
            guard isActive else { return }
            updateMovingPlatform(deltaTime: deltaTime)
        case .conveyor(let direction):
            guard isActive else { return }
            applyConveyorForce(direction: direction)
        default:
            break
        }
    }
    
    private func updateMovingPlatform(deltaTime: TimeInterval) {
        let target = movingForward ? endPosition : startPosition
        let direction = CGVector(dx: target.x - position.x, dy: target.y - position.y)
        let distance = hypot(direction.dx, direction.dy)
        
        if distance < 5 {
            movingForward.toggle()
        } else {
            let normalizedX = direction.dx / distance
            let normalizedY = direction.dy / distance
            position.x += normalizedX * moveSpeed * deltaTime
            position.y += normalizedY * moveSpeed * deltaTime
        }
    }
    
    private func applyConveyorForce(direction: CGFloat) {
    }
    
    func shouldRespondToButton(id: Int) -> Bool {
        connectedButtonIds.contains(id)
    }
    
    func reset() {
        isActive = false
        movingForward = true
        
        switch type {
        case .movingPlatform:
            position = startPosition
        case .laser:
            alpha = 1.0
        default:
            break
        }
    }
}
