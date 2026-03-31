import SpriteKit

protocol MainMenuSceneDelegate: AnyObject {
    func mainMenuDidTapPlay()
    func mainMenuDidTapSettings()
    func mainMenuDidTapStatistics()
}

final class MainMenuScene: SKScene {
    
    weak var menuDelegate: MainMenuSceneDelegate?
    
    private var titleLabel: SKLabelNode!
    private var playButton: SKShapeNode!
    private var statisticsButton: SKShapeNode!
    private var settingsButton: SKShapeNode!
    
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.15, alpha: 1.0)
        setupTitle()
        setupButtons()
        setupBackgroundAnimation()
    }
    
    private func setupTitle() {
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = "ECHO LOOP"
        titleLabel.fontSize = 44
        titleLabel.fontColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        titleLabel.zPosition = 10
        addChild(titleLabel)
        
        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Regular")
        subtitle.text = "Time Distortion Puzzle"
        subtitle.fontSize = 16
        subtitle.fontColor = UIColor(white: 0.6, alpha: 1.0)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.72 - 35)
        subtitle.zPosition = 10
        addChild(subtitle)
        
        let pulseAction = SKAction.sequence([
            SKAction.scale(to: 1.03, duration: 1.5),
            SKAction.scale(to: 1.0, duration: 1.5)
        ])
        titleLabel.run(SKAction.repeatForever(pulseAction))
    }
    
    private func setupButtons() {
        playButton = createButton(text: "PLAY", position: CGPoint(x: size.width / 2, y: size.height * 0.48), primary: true)
        playButton.name = "playButton"
        addChild(playButton)
        
        statisticsButton = createButton(text: "STATISTICS", position: CGPoint(x: size.width / 2, y: size.height * 0.38), primary: false)
        statisticsButton.name = "statisticsButton"
        addChild(statisticsButton)
        
        settingsButton = createButton(text: "SETTINGS", position: CGPoint(x: size.width / 2, y: size.height * 0.28), primary: false)
        settingsButton.name = "settingsButton"
        addChild(settingsButton)
    }
    
    private func createButton(text: String, position: CGPoint, primary: Bool) -> SKShapeNode {
        let button = SKShapeNode(rectOf: CGSize(width: 220, height: 50), cornerRadius: 12)
        if primary {
            button.fillColor = UIColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0)
            button.strokeColor = UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0)
        } else {
            button.fillColor = UIColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
            button.strokeColor = UIColor(red: 0.25, green: 0.35, blue: 0.55, alpha: 1.0)
        }
        button.lineWidth = 2
        button.position = position
        button.zPosition = 10
        
        let label = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        label.text = text
        label.fontSize = 18
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        button.addChild(label)
        
        return button
    }
    
    private func setupBackgroundAnimation() {
        let spawnEcho = SKAction.run { [weak self] in
            self?.createEchoEffect()
        }
        let wait = SKAction.wait(forDuration: 2.5)
        run(SKAction.repeatForever(SKAction.sequence([spawnEcho, wait])))
    }
    
    private func createEchoEffect() {
        let echo = SKShapeNode(circleOfRadius: 15)
        echo.fillColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 0.15)
        echo.strokeColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 0.3)
        echo.lineWidth = 1.5
        echo.position = CGPoint(
            x: CGFloat.random(in: 40...(size.width - 40)),
            y: CGFloat.random(in: 40...(size.height - 40))
        )
        echo.zPosition = 1
        addChild(echo)
        
        let expand = SKAction.scale(to: 4.0, duration: 2.5)
        let fadeOut = SKAction.fadeOut(withDuration: 2.5)
        let remove = SKAction.removeFromParent()
        
        echo.run(SKAction.sequence([SKAction.group([expand, fadeOut]), remove]))
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        if isButton(playButton, at: location) {
            animateButtonPress(playButton) { [weak self] in
                self?.menuDelegate?.mainMenuDidTapPlay()
            }
            return
        }
        
        if isButton(statisticsButton, at: location) {
            animateButtonPress(statisticsButton) { [weak self] in
                self?.menuDelegate?.mainMenuDidTapStatistics()
            }
            return
        }
        
        if isButton(settingsButton, at: location) {
            animateButtonPress(settingsButton) { [weak self] in
                self?.menuDelegate?.mainMenuDidTapSettings()
            }
            return
        }
    }
    
    private func isButton(_ button: SKShapeNode, at point: CGPoint) -> Bool {
        let frame = CGRect(x: button.position.x - 115, y: button.position.y - 30, width: 230, height: 60)
        return frame.contains(point)
    }
    
    private func animateButtonPress(_ button: SKShapeNode, completion: @escaping () -> Void) {
        let scaleDown = SKAction.scale(to: 0.95, duration: 0.08)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.08)
        button.run(SKAction.sequence([scaleDown, scaleUp])) {
            completion()
        }
    }
}
