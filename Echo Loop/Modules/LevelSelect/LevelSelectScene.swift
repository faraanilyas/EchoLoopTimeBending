import SpriteKit

protocol LevelSelectSceneDelegate: AnyObject {
    func levelSelectDidChooseLevel(_ levelId: Int)
    func levelSelectDidTapBack()
}

final class LevelSelectScene: SKScene {
    
    weak var levelDelegate: LevelSelectSceneDelegate?
    
    private var levelButtons: [SKShapeNode] = []
    private var backButton: SKShapeNode!
    
    private let levelManager = LevelManager.shared
    private let progressManager = LevelProgressManager.shared
    
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1.0)
        setupTitle()
        setupLevelGrid()
        setupBackButton()
    }
    
    private func setupTitle() {
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "SELECT LEVEL"
        title.fontSize = 36
        title.fontColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.85)
        title.zPosition = 10
        addChild(title)
    }
    
    private func setupLevelGrid() {
        let totalLevels = levelManager.getTotalLevelCount()
        let columns = 3
        let buttonSize: CGFloat = 70
        let spacing: CGFloat = 20
        
        let totalWidth = CGFloat(columns) * buttonSize + CGFloat(columns - 1) * spacing
        let startX = (size.width - totalWidth) / 2 + buttonSize / 2
        let startY = size.height * 0.6
        
        for i in 0..<totalLevels {
            let levelId = i + 1
            let row = i / columns
            let col = i % columns
            
            let x = startX + CGFloat(col) * (buttonSize + spacing)
            let y = startY - CGFloat(row) * (buttonSize + spacing)
            
            let button = createLevelButton(levelId: levelId, position: CGPoint(x: x, y: y), size: buttonSize)
            levelButtons.append(button)
            addChild(button)
        }
    }
    
    private func createLevelButton(levelId: Int, position: CGPoint, size: CGFloat) -> SKShapeNode {
        let isUnlocked = progressManager.isLevelUnlocked(levelId)
        let progress = progressManager.getProgress(for: levelId)
        
        let button = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 10)
        button.position = position
        button.name = "level_\(levelId)"
        button.zPosition = 10
        
        if isUnlocked {
            button.fillColor = UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1.0)
            button.strokeColor = UIColor(red: 0.3, green: 0.5, blue: 0.8, alpha: 1.0)
        } else {
            button.fillColor = UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1.0)
            button.strokeColor = UIColor(red: 0.3, green: 0.3, blue: 0.35, alpha: 1.0)
        }
        button.lineWidth = 2
        
        let numberLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        numberLabel.text = "\(levelId)"
        numberLabel.fontSize = 24
        numberLabel.fontColor = isUnlocked ? .white : .gray
        numberLabel.verticalAlignmentMode = .center
        numberLabel.position = CGPoint(x: 0, y: 5)
        button.addChild(numberLabel)
        
        if let levelProgress = progress, levelProgress.isCompleted {
            guard let levelData = levelManager.getLevel(levelId) else { return button }
            let stars = progressManager.getStarRating(for: levelId, levelData: levelData)
            let starsLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
            starsLabel.text = String(repeating: "★", count: stars) + String(repeating: "☆", count: 3 - stars)
            starsLabel.fontSize = 12
            starsLabel.fontColor = UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)
            starsLabel.position = CGPoint(x: 0, y: -20)
            button.addChild(starsLabel)
        }
        
        if !isUnlocked {
            let lockIcon = SKLabelNode(fontNamed: "AvenirNext-Regular")
            lockIcon.text = "🔒"
            lockIcon.fontSize = 16
            lockIcon.position = CGPoint(x: 0, y: -20)
            button.addChild(lockIcon)
        }
        
        return button
    }
    
    private func setupBackButton() {
        backButton = SKShapeNode(rectOf: CGSize(width: 100, height: 40), cornerRadius: 8)
        backButton.fillColor = UIColor(red: 0.3, green: 0.2, blue: 0.2, alpha: 1.0)
        backButton.strokeColor = UIColor(red: 0.5, green: 0.3, blue: 0.3, alpha: 1.0)
        backButton.lineWidth = 2
        backButton.position = CGPoint(x: size.width / 2, y: size.height * 0.15)
        backButton.name = "backButton"
        backButton.zPosition = 10
        
        let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
        label.text = "BACK"
        label.fontSize = 16
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        backButton.addChild(label)
        
        addChild(backButton)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)
        
        for node in nodes {
            if let name = node.name, name.hasPrefix("level_") {
                let levelId = Int(name.replacingOccurrences(of: "level_", with: "")) ?? 1
                if progressManager.isLevelUnlocked(levelId) {
                    animateButtonPress(node as? SKShapeNode) { [weak self] in
                        self?.levelDelegate?.levelSelectDidChooseLevel(levelId)
                    }
                }
                return
            }
            
            if let parent = node.parent, let parentName = parent.name, parentName.hasPrefix("level_") {
                let levelId = Int(parentName.replacingOccurrences(of: "level_", with: "")) ?? 1
                if progressManager.isLevelUnlocked(levelId) {
                    animateButtonPress(parent as? SKShapeNode) { [weak self] in
                        self?.levelDelegate?.levelSelectDidChooseLevel(levelId)
                    }
                }
                return
            }
            
            if node.name == "backButton" || node.parent?.name == "backButton" {
                animateButtonPress(backButton) { [weak self] in
                    self?.levelDelegate?.levelSelectDidTapBack()
                }
                return
            }
        }
    }
    
    private func animateButtonPress(_ button: SKShapeNode?, completion: @escaping () -> Void) {
        guard let button = button else {
            completion()
            return
        }
        
        let scaleDown = SKAction.scale(to: 0.95, duration: 0.1)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        button.run(SKAction.sequence([scaleDown, scaleUp])) {
            completion()
        }
    }
}
