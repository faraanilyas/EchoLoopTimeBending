import SpriteKit

protocol DoorDelegate: AnyObject {
    func playerEnteredDoor(_ door: Door)
}

final class Door: SKSpriteNode {
    
    weak var delegate: DoorDelegate?
    
    let doorId: Int
    private(set) var isOpen = false
    private var requiredButtonIds: [Int] = []
    private var activeButtonIds: Set<Int> = []
    
    private let closedColor = UIColor(red: 0.4, green: 0.2, blue: 0.2, alpha: 1.0)
    private let openColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
    
    init(id: Int, position: CGPoint, requiredButtons: [Int]) {
        self.doorId = id
        self.requiredButtonIds = requiredButtons
        
        let size = CGSize(width: 50, height: 80)
        let initialColor = requiredButtons.isEmpty ? UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0) : UIColor(red: 0.4, green: 0.2, blue: 0.2, alpha: 1.0)
        super.init(texture: nil, color: initialColor, size: size)
        
        self.position = position
        self.isOpen = requiredButtons.isEmpty
        setupPhysics()
        setupVisuals()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.door
        physicsBody?.contactTestBitMask = PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.isDynamic = false
    }
    
    private func setupVisuals() {
        let frameColor = isOpen ? openColor : closedColor
        let frame = SKShapeNode(rectOf: CGSize(width: size.width + 4, height: size.height + 4), cornerRadius: 3)
        frame.strokeColor = frameColor
        frame.fillColor = .clear
        frame.lineWidth = 2
        frame.zPosition = 1
        frame.name = "frame"
        addChild(frame)
        
        let indicator = SKShapeNode(circleOfRadius: 8)
        indicator.fillColor = isOpen ? .green : .red
        indicator.strokeColor = .clear
        indicator.position = CGPoint(x: 0, y: size.height / 2 - 15)
        indicator.zPosition = 2
        indicator.name = "indicator"
        addChild(indicator)
    }
    
    func buttonActivated(id: Int) {
        guard requiredButtonIds.contains(id) else { return }
        activeButtonIds.insert(id)
        updateState()
    }
    
    func buttonDeactivated(id: Int) {
        activeButtonIds.remove(id)
        updateState()
    }
    
    private func updateState() {
        let shouldBeOpen = requiredButtonIds.allSatisfy { activeButtonIds.contains($0) }
        
        guard isOpen != shouldBeOpen else { return }
        
        isOpen = shouldBeOpen
        
        let targetColor = isOpen ? openColor : closedColor
        run(SKAction.colorize(with: targetColor, colorBlendFactor: 1.0, duration: 0.3))
        
        if let frame = childNode(withName: "frame") as? SKShapeNode {
            frame.strokeColor = targetColor
        }
        
        if let indicator = childNode(withName: "indicator") as? SKShapeNode {
            indicator.fillColor = isOpen ? .green : .red
        }
        
        if isOpen {
            let pulse = SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.2),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])
            run(pulse)
        }
    }
    
    func playerEntered() {
        guard isOpen else { return }
        delegate?.playerEnteredDoor(self)
    }
    
    func reset() {
        activeButtonIds.removeAll()
        isOpen = requiredButtonIds.isEmpty
        
        let currentColor = isOpen ? openColor : closedColor
        color = currentColor
        
        if let frame = childNode(withName: "frame") as? SKShapeNode {
            frame.strokeColor = currentColor
        }
        
        if let indicator = childNode(withName: "indicator") as? SKShapeNode {
            indicator.fillColor = isOpen ? .green : .red
        }
    }
}
