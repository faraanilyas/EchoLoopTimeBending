import SpriteKit

final class Player: SKSpriteNode {
    
    private let moveSpeed: CGFloat = 200
    private let jumpForce: CGFloat = 180
    private var groundContacts: Int = 0
    private var moveDirection: CGFloat = 0
    private var canJump = true
    
    var isInteracting = false
    
    var isGrounded: Bool {
        groundContacts > 0
    }
    
    init() {
        let size = CGSize(width: 40, height: 60)
        let color = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        super.init(texture: nil, color: color, size: size)
        
        setupPhysics()
        setupGlow()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.contactTestBitMask = PhysicsCategory.ground | PhysicsCategory.platform | PhysicsCategory.button | PhysicsCategory.door | PhysicsCategory.enemy
        physicsBody?.collisionBitMask = PhysicsCategory.ground | PhysicsCategory.platform
        physicsBody?.allowsRotation = false
        physicsBody?.friction = 0.3
        physicsBody?.restitution = 0
        physicsBody?.linearDamping = 0.1
    }
    
    private func setupGlow() {
        let glowNode = SKEffectNode()
        glowNode.shouldRasterize = true
        glowNode.filter = CIFilter(name: "CIGaussianBlur", parameters: ["inputRadius": 10])
        
        let glowSprite = SKSpriteNode(color: color, size: CGSize(width: size.width + 10, height: size.height + 10))
        glowSprite.alpha = 0.5
        glowNode.addChild(glowSprite)
        glowNode.zPosition = -1
        addChild(glowNode)
    }
    
    func move(direction: CGFloat) {
        moveDirection = direction
    }
    
    func tryJump() {
        guard isGrounded && canJump else { return }
        physicsBody?.applyImpulse(CGVector(dx: 0, dy: jumpForce))
        canJump = false
    }
    
    func releaseJump() {
        canJump = true
    }
    
    func landed() {
        groundContacts += 1
    }
    
    func leftGround() {
        groundContacts = max(0, groundContacts - 1)
    }
    
    func interact() {
        isInteracting = true
    }
    
    func stopInteract() {
        isInteracting = false
    }
    
    func update(deltaTime: TimeInterval) {
        let velocity = physicsBody?.velocity ?? .zero
        physicsBody?.velocity = CGVector(dx: moveDirection * moveSpeed, dy: velocity.dy)
    }
    
    func reset(to position: CGPoint) {
        self.position = position
        physicsBody?.velocity = .zero
        groundContacts = 1
        moveDirection = 0
        isInteracting = false
        canJump = true
    }
}

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let player: UInt32 = 0x1 << 0
    static let ground: UInt32 = 0x1 << 1
    static let platform: UInt32 = 0x1 << 2
    static let button: UInt32 = 0x1 << 3
    static let door: UInt32 = 0x1 << 4
    static let enemy: UInt32 = 0x1 << 5
    static let ghost: UInt32 = 0x1 << 6
    static let mechanism: UInt32 = 0x1 << 7
}
