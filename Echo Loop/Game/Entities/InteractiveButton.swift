import SpriteKit

protocol InteractiveButtonDelegate: AnyObject {
    func buttonStateChanged(_ button: InteractiveButton, isPressed: Bool)
}

final class InteractiveButton: SKSpriteNode {
    
    weak var delegate: InteractiveButtonDelegate?
    
    let buttonId: Int
    private(set) var isPressed = false
    
    private let releasedColor = UIColor(red: 0.3, green: 0.3, blue: 0.5, alpha: 1.0)
    private let pressedColor = UIColor(red: 0.2, green: 1.0, blue: 0.5, alpha: 1.0)
    
    private var entitiesOnButton: Set<String> = []
    
    init(id: Int, position: CGPoint) {
        self.buttonId = id
        
        let size = CGSize(width: 60, height: 20)
        super.init(texture: nil, color: releasedColor, size: size)
        
        self.position = position
        setupPhysics()
        setupGlow()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.button
        physicsBody?.contactTestBitMask = PhysicsCategory.player | PhysicsCategory.ghost
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.isDynamic = false
    }
    
    private func setupGlow() {
        let glowNode = SKShapeNode(rectOf: CGSize(width: size.width + 10, height: size.height + 10), cornerRadius: 5)
        glowNode.fillColor = releasedColor.withAlphaComponent(0.3)
        glowNode.strokeColor = .clear
        glowNode.zPosition = -1
        glowNode.name = "glow"
        addChild(glowNode)
    }
    
    func entityEntered(id: String) {
        entitiesOnButton.insert(id)
        updateState()
    }
    
    func entityExited(id: String) {
        entitiesOnButton.remove(id)
        updateState()
    }
    
    private func updateState() {
        let shouldBePressed = !entitiesOnButton.isEmpty
        
        guard isPressed != shouldBePressed else { return }
        
        isPressed = shouldBePressed
        color = isPressed ? pressedColor : releasedColor
        
        if let glow = childNode(withName: "glow") as? SKShapeNode {
            glow.fillColor = (isPressed ? pressedColor : releasedColor).withAlphaComponent(0.3)
        }
        
        let scale: CGFloat = isPressed ? 0.9 : 1.0
        run(SKAction.scale(to: scale, duration: 0.1))
        
        delegate?.buttonStateChanged(self, isPressed: isPressed)
    }
    
    func reset() {
        entitiesOnButton.removeAll()
        isPressed = false
        color = releasedColor
        setScale(1.0)
        
        if let glow = childNode(withName: "glow") as? SKShapeNode {
            glow.fillColor = releasedColor.withAlphaComponent(0.3)
        }
    }
}
