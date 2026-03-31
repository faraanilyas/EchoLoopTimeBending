import SpriteKit

protocol GameplaySceneDelegate: AnyObject {
    func gameplayDidComplete(levelId: Int, echoCount: Int, completionTime: TimeInterval)
    func gameplayDidRequestPause()
    func gameplayDidRequestRestart()
    func gameplayDidRequestExit()
}

final class GameplayScene: SKScene {
    
    weak var gameDelegate: GameplaySceneDelegate?
    
    private var levelData: LevelData!
    private var player: Player!
    private var buttons: [InteractiveButton] = []
    private var enemies: [Enemy] = []
    private var mechanisms: [Mechanism] = []
    private var doors: [Door] = []
    
    private var actionRecorder = ActionRecorder()
    private var echoManager: EchoManager!
    private var timelineController = TimelineController()
    
    private var isRecording = false
    private var isPlayback = false
    private var lastUpdateTime: TimeInterval = 0
    
    private var hudLayer: SKNode!
    private var echoCountLabel: SKLabelNode!
    private var recordButton: SKShapeNode!
    private var playButton: SKShapeNode!
    private var restartButton: SKShapeNode!
    private var exitButton: SKShapeNode!
    private var tutorialLabel: SKLabelNode?
    private var timelineBar: SKShapeNode!
    private var timelineProgress: SKShapeNode!
    
    private var joystickBase: SKShapeNode!
    private var joystickKnob: SKShapeNode!
    private var joystickTouch: UITouch?
    
    private var gameAreaBottom: CGFloat = 0
    private var gameAreaTop: CGFloat = 0
    private var groundHeight: CGFloat = 100
    private let progressManager = LevelProgressManager.shared
    private var levelStartTime: TimeInterval = 0
    
    func configure(with levelData: LevelData) {
        self.levelData = levelData
    }
    
    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 1.0)
        
        gameAreaBottom = 180
        gameAreaTop = size.height - 80
        groundHeight = gameAreaBottom
        
        physicsWorld.gravity = CGVector(dx: 0, dy: -20)
        physicsWorld.contactDelegate = self
        
        echoManager = EchoManager(scene: self)
        timelineController.delegate = self
        
        setupLevel()
        setupHUD()
        setupJoystick()
        
        progressManager.recordAttempt(levelData.id, echosUsed: 0)
    }
    
    private func scalePosition(_ point: CGPoint, originalWidth: CGFloat = 400, originalHeight: CGFloat = 300) -> CGPoint {
        let gameWidth = size.width - 40
        let gameHeight = gameAreaTop - gameAreaBottom
        
        let scaleX = gameWidth / originalWidth
        let scaleY = gameHeight / originalHeight
        
        let scaledX = 20 + point.x * scaleX
        let scaledY = gameAreaBottom + point.y * scaleY
        
        return CGPoint(x: scaledX, y: scaledY)
    }
    
    private func scaleSize(_ originalSize: CGSize, originalWidth: CGFloat = 400) -> CGSize {
        let gameWidth = size.width - 40
        let scale = gameWidth / originalWidth
        return CGSize(width: originalSize.width * scale, height: originalSize.height * scale)
    }
    
    private func setupLevel() {
        setupGround()
        setupPlatforms()
        setupPlayer()
        setupButtons()
        setupDoors()
        setupEnemies()
        setupMechanisms()
        
        if let tutorial = levelData.tutorialText {
            showTutorial(tutorial)
        }
    }
    
    private func setupGround() {
        let groundNode = SKSpriteNode(color: UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1.0), size: CGSize(width: size.width, height: 40))
        groundNode.position = CGPoint(x: size.width / 2, y: gameAreaBottom - 20)
        groundNode.physicsBody = SKPhysicsBody(rectangleOf: groundNode.size)
        groundNode.physicsBody?.categoryBitMask = PhysicsCategory.ground
        groundNode.physicsBody?.isDynamic = false
        groundNode.zPosition = 10
        addChild(groundNode)
    }
    
    private func setupPlatforms() {
        for config in levelData.platforms {
            let scaledPos = scalePosition(config.position)
            let scaledSize = scaleSize(config.size)
            
            let platform = SKSpriteNode(color: UIColor(red: 0.3, green: 0.3, blue: 0.4, alpha: 1.0), size: scaledSize)
            platform.position = scaledPos
            platform.physicsBody = SKPhysicsBody(rectangleOf: scaledSize)
            platform.physicsBody?.categoryBitMask = PhysicsCategory.platform
            platform.physicsBody?.isDynamic = false
            platform.zPosition = 10
            addChild(platform)
        }
    }
    
    private func setupPlayer() {
        player = Player()
        let scaledSpawn = scalePosition(levelData.playerSpawn)
        player.position = CGPoint(x: scaledSpawn.x, y: scaledSpawn.y + 50)
        player.zPosition = 100
        addChild(player)
    }
    
    private func setupButtons() {
        for config in levelData.buttons {
            let scaledPos = scalePosition(config.position)
            let button = InteractiveButton(id: config.id, position: scaledPos)
            button.delegate = self
            button.zPosition = 50
            buttons.append(button)
            addChild(button)
        }
    }
    
    private func setupDoors() {
        for config in levelData.doors {
            let scaledPos = scalePosition(config.position)
            let door = Door(id: config.id, position: CGPoint(x: scaledPos.x, y: scaledPos.y + 40), requiredButtons: config.requiredButtons)
            door.delegate = self
            door.zPosition = 40
            doors.append(door)
            addChild(door)
        }
    }
    
    private func setupEnemies() {
        for config in levelData.enemies {
            let scaledPos = scalePosition(config.position)
            let scaledWaypoints = config.waypoints.map { scalePosition($0) }
            let enemy = Enemy(position: scaledPos, waypoints: scaledWaypoints)
            enemy.zPosition = 80
            enemies.append(enemy)
            addChild(enemy)
        }
    }
    
    private func setupMechanisms() {
        for config in levelData.mechanisms {
            let scaledPos = scalePosition(config.position)
            let scaledEnd = config.endPosition.map { scalePosition($0) }
            
            let type: MechanismType
            switch config.type {
            case "movingPlatform":
                type = .movingPlatform(start: scaledPos, end: scaledEnd ?? scaledPos)
            case "laser":
                type = .laser
            case "conveyor":
                type = .conveyor(direction: 1.0)
            default:
                continue
            }
            
            let mechanism = Mechanism(id: config.id, type: type, connectedButtons: config.connectedButtons)
            mechanism.position = scaledPos
            mechanism.zPosition = 30
            mechanisms.append(mechanism)
            addChild(mechanism)
        }
    }
    
    private func showTutorial(_ text: String) {
        tutorialLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        tutorialLabel?.text = text
        tutorialLabel?.fontSize = 15
        tutorialLabel?.fontColor = UIColor(white: 0.7, alpha: 1.0)
        tutorialLabel?.position = CGPoint(x: size.width / 2, y: size.height - 130)
        tutorialLabel?.zPosition = 501
        
        if let label = tutorialLabel {
            addChild(label)
        }
    }
    
    private func setupHUD() {
        hudLayer = SKNode()
        hudLayer.zPosition = 500
        addChild(hudLayer)
        
        let panelHeight: CGFloat = 46
        let topInset: CGFloat = 60
        let panelY = size.height - topInset - panelHeight / 2
        
        let topPanel = SKShapeNode(rectOf: CGSize(width: size.width - 32, height: panelHeight), cornerRadius: 12)
        topPanel.fillColor = UIColor(white: 0.1, alpha: 0.9)
        topPanel.strokeColor = UIColor(white: 0.3, alpha: 0.5)
        topPanel.lineWidth = 1
        topPanel.position = CGPoint(x: size.width / 2, y: panelY)
        hudLayer.addChild(topPanel)
        
        echoCountLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        echoCountLabel.fontSize = 17
        echoCountLabel.fontColor = .white
        echoCountLabel.horizontalAlignmentMode = .left
        echoCountLabel.verticalAlignmentMode = .center
        echoCountLabel.position = CGPoint(x: 28, y: panelY)
        updateEchoCountLabel()
        hudLayer.addChild(echoCountLabel)
        
        setupControlButtons(panelY: panelY)
    }
    
    private func setupControlButtons(panelY: CGFloat) {
        recordButton = createControlButton(text: "REC", color: UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0), width: 52)
        recordButton.position = CGPoint(x: size.width - 122, y: panelY)
        recordButton.name = "recordButton"
        hudLayer.addChild(recordButton)
        
        playButton = createControlButton(text: "PLAY", color: UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0), width: 52)
        playButton.position = CGPoint(x: size.width - 60, y: panelY)
        playButton.name = "playButton"
        hudLayer.addChild(playButton)
        
        let bottomY: CGFloat = 55
        
        exitButton = createControlButton(text: "✕", color: UIColor(red: 0.5, green: 0.2, blue: 0.2, alpha: 1.0), width: 44)
        exitButton.position = CGPoint(x: 38, y: bottomY)
        exitButton.name = "exitButton"
        hudLayer.addChild(exitButton)
        
        restartButton = createControlButton(text: "↻", color: UIColor(red: 0.5, green: 0.5, blue: 0.2, alpha: 1.0), width: 44)
        restartButton.position = CGPoint(x: 92, y: bottomY)
        restartButton.name = "restartButton"
        hudLayer.addChild(restartButton)
    }
    
    private func createControlButton(text: String, color: UIColor, width: CGFloat = 50) -> SKShapeNode {
        let button = SKShapeNode(rectOf: CGSize(width: width, height: 32), cornerRadius: 8)
        button.fillColor = color
        button.strokeColor = color.withAlphaComponent(0.3)
        button.lineWidth = 1
        
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = 13
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        button.addChild(label)
        
        return button
    }
    
    private func setupJoystick() {
        let baseRadius: CGFloat = 60
        let knobRadius: CGFloat = 30
        
        joystickBase = SKShapeNode(circleOfRadius: baseRadius)
        joystickBase.fillColor = UIColor(white: 0.2, alpha: 0.6)
        joystickBase.strokeColor = UIColor(white: 0.6, alpha: 0.8)
        joystickBase.lineWidth = 3
        joystickBase.position = CGPoint(x: size.width - 100, y: 120)
        joystickBase.zPosition = 400
        addChild(joystickBase)
        
        joystickKnob = SKShapeNode(circleOfRadius: knobRadius)
        joystickKnob.fillColor = UIColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 0.9)
        joystickKnob.strokeColor = UIColor(red: 0.4, green: 0.9, blue: 1.0, alpha: 1.0)
        joystickKnob.lineWidth = 3
        joystickKnob.zPosition = 401
        joystickBase.addChild(joystickKnob)
    }
    
    private func updateEchoCountLabel() {
        echoCountLabel.text = "Echoes: \(echoManager.echoCount)/\(levelData.maxEchos)"
    }
    
    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            levelStartTime = currentTime
        }
        let deltaTime = lastUpdateTime == 0 ? 0 : currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        
        player.update(deltaTime: deltaTime)
        
        if player.position.y < gameAreaBottom - 100 {
            restartLevel()
            return
        }
        
        for enemy in enemies {
            enemy.update(deltaTime: deltaTime)
            
            if enemy.canDetect(playerPosition: player.position) {
                restartLevel()
                return
            }
        }
        
        for mechanism in mechanisms {
            mechanism.update(deltaTime: deltaTime)
        }
        
        if isRecording {
            timelineController.update(at: currentTime)
            actionRecorder.recordAction(type: .idle, position: player.position, at: currentTime)
        }
        
        if isPlayback {
            timelineController.update(at: currentTime)
            echoManager.updateGhosts(at: timelineController.currentTime)
        }
        
        if echoManager.hasActiveGhosts {
            checkGhostButtonCollisions()
        }
    }
    
    private var activeGhostButtonPairs: Set<String> = []
    
    private func checkGhostButtonCollisions() {
        let ghostPositions = echoManager.getGhostPositions()
        var currentPairs: Set<String> = []
        
        for (ghostId, ghostPos) in ghostPositions {
            for button in buttons {
                let dx = abs(ghostPos.x - button.position.x)
                let dy = abs(ghostPos.y - button.position.y)
                let isOverlapping = dx < 50 && dy < 50
                
                let pairId = "\(ghostId)_\(button.buttonId)"
                
                if isOverlapping {
                    currentPairs.insert(pairId)
                    if !activeGhostButtonPairs.contains(pairId) {
                        button.entityEntered(id: ghostId)
                    }
                }
            }
            
            for enemy in enemies {
                let distance = hypot(ghostPos.x - enemy.position.x, ghostPos.y - enemy.position.y)
                if distance < 80 {
                    enemy.distract()
                }
            }
        }
        
        for pairId in activeGhostButtonPairs {
            if !currentPairs.contains(pairId) {
                let parts = pairId.split(separator: "_")
                if parts.count >= 2, let buttonId = Int(parts.last!) {
                    let ghostId = parts.dropLast().joined(separator: "_")
                    if let button = buttons.first(where: { $0.buttonId == buttonId }) {
                        button.entityExited(id: ghostId)
                    }
                }
            }
        }
        
        activeGhostButtonPairs = currentPairs
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        if checkHUDButtonTap(at: location) {
            return
        }
        
        if joystickBase.contains(location) {
            joystickTouch = touch
            updateJoystick(touch: touch)
        }
    }
    
    private func checkHUDButtonTap(at location: CGPoint) -> Bool {
        let tapAreaSize: CGFloat = 60
        let tapAreaHeight: CGFloat = 50
        
        let recFrame = CGRect(
            x: recordButton.position.x - tapAreaSize / 2,
            y: recordButton.position.y - tapAreaHeight / 2,
            width: tapAreaSize,
            height: tapAreaHeight
        )
        if recFrame.contains(location) {
            toggleRecording()
            return true
        }
        
        let playFrame = CGRect(
            x: playButton.position.x - tapAreaSize / 2,
            y: playButton.position.y - tapAreaHeight / 2,
            width: tapAreaSize,
            height: tapAreaHeight
        )
        if playFrame.contains(location) {
            startPlayback()
            return true
        }
        
        let exitFrame = CGRect(
            x: exitButton.position.x - tapAreaSize / 2,
            y: exitButton.position.y - tapAreaHeight / 2,
            width: tapAreaSize,
            height: tapAreaHeight
        )
        if exitFrame.contains(location) {
            gameDelegate?.gameplayDidRequestExit()
            return true
        }
        
        let restartFrame = CGRect(
            x: restartButton.position.x - tapAreaSize / 2,
            y: restartButton.position.y - tapAreaHeight / 2,
            width: tapAreaSize,
            height: tapAreaHeight
        )
        if restartFrame.contains(location) {
            restartLevel()
            return true
        }
        
        return false
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch == joystickTouch {
                updateJoystick(touch: touch)
            }
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch == joystickTouch {
                joystickTouch = nil
                joystickKnob.position = .zero
                player.move(direction: 0)
                player.releaseJump()
            }
        }
    }
    
    private func updateJoystick(touch: UITouch) {
        let location = touch.location(in: joystickBase)
        let maxDistance: CGFloat = 50
        
        var distance = hypot(location.x, location.y)
        let angle = atan2(location.y, location.x)
        
        if distance > maxDistance {
            distance = maxDistance
        }
        
        joystickKnob.position = CGPoint(x: cos(angle) * distance, y: sin(angle) * distance)
        
        let normalizedX = joystickKnob.position.x / maxDistance
        player.move(direction: normalizedX)
        
        if joystickKnob.position.y > 30 && !isPlayback {
            player.tryJump()
        }
    }
    
    
    private func toggleRecording() {
        guard !isPlayback else { return }
        
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        guard echoManager.echoCount < levelData.maxEchos else { return }
        
        isRecording = true
        actionRecorder.startRecording(at: lastUpdateTime)
        timelineController.startRecording(at: lastUpdateTime)
        
        recordButton.fillColor = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
    }
    
    private func stopRecording() {
        isRecording = false
        timelineController.stopRecording()
        
        if let timeline = actionRecorder.stopRecording() {
            echoManager.addTimeline(timeline)
            updateEchoCountLabel()
        }
        
        recordButton.fillColor = UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1.0)
        resetPlayerPosition()
    }
    
    private func startPlayback() {
        guard !isRecording else { return }
        guard echoManager.echoCount > 0 else { return }
        
        isPlayback = true
        echoManager.removeAllGhosts()
        activeGhostButtonPairs.removeAll()
        echoManager.spawnGhosts()
        timelineController.startPlayback(duration: echoManager.maxDuration, at: lastUpdateTime)
        resetPlayerPosition()
    }
    
    private func stopPlayback() {
        isPlayback = false
        timelineController.reset()
    }
    
    private func resetPlayerPosition() {
        let scaledSpawn = scalePosition(levelData.playerSpawn)
        player.reset(to: CGPoint(x: scaledSpawn.x, y: scaledSpawn.y + 50))
        
        for button in buttons {
            button.reset()
        }
        
        for door in doors {
            door.reset()
        }
    }
    
    private func restartLevel() {
        let echosUsedThisAttempt = echoManager.echoCount
        
        stopRecording()
        stopPlayback()
        echoManager.clearTimelines()
        activeGhostButtonPairs.removeAll()
        updateEchoCountLabel()
        resetPlayerPosition()
        levelStartTime = lastUpdateTime
        
        for (index, enemy) in enemies.enumerated() {
            if index < levelData.enemies.count {
                let scaledPos = scalePosition(levelData.enemies[index].position)
                enemy.reset(to: scaledPos)
            }
        }
        
        for mechanism in mechanisms {
            mechanism.reset()
        }
        
        progressManager.recordAttempt(levelData.id, echosUsed: echosUsedThisAttempt)
    }
    
    private func completeLevel() {
        let completionTime = lastUpdateTime - levelStartTime
        gameDelegate?.gameplayDidComplete(levelId: levelData.id, echoCount: echoManager.echoCount, completionTime: completionTime)
    }
}

extension GameplayScene: SKPhysicsContactDelegate {
    
    func didBegin(_ contact: SKPhysicsContact) {
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB
        
        handleContact(bodyA: bodyA, bodyB: bodyB)
    }
    
    func didEnd(_ contact: SKPhysicsContact) {
        let bodyA = contact.bodyA
        let bodyB = contact.bodyB
        
        handleContactEnd(bodyA: bodyA, bodyB: bodyB)
    }
    
    private func handleContact(bodyA: SKPhysicsBody, bodyB: SKPhysicsBody) {
        let categories = bodyA.categoryBitMask | bodyB.categoryBitMask
        
        if categories == (PhysicsCategory.player | PhysicsCategory.ground) ||
           categories == (PhysicsCategory.player | PhysicsCategory.platform) {
            player.landed()
        }
        
        if categories == (PhysicsCategory.player | PhysicsCategory.button) {
            if let button = (bodyA.node as? InteractiveButton) ?? (bodyB.node as? InteractiveButton) {
                button.entityEntered(id: "player")
            }
        }
        
        if categories == (PhysicsCategory.player | PhysicsCategory.door) {
            if let door = (bodyA.node as? Door) ?? (bodyB.node as? Door) {
                door.playerEntered()
            }
        }
        
        if categories == (PhysicsCategory.player | PhysicsCategory.enemy) {
            restartLevel()
        }
        
        if categories == (PhysicsCategory.ghost | PhysicsCategory.button) {
            if let button = (bodyA.node as? InteractiveButton) ?? (bodyB.node as? InteractiveButton),
               let ghost = (bodyA.node as? EchoGhost) ?? (bodyB.node as? EchoGhost) {
                button.entityEntered(id: "ghost_\(ghost.hash)")
            }
        }
        
        if categories == (PhysicsCategory.ghost | PhysicsCategory.enemy) {
            if let enemy = (bodyA.node as? Enemy) ?? (bodyB.node as? Enemy) {
                enemy.distract()
            }
        }
    }
    
    private func handleContactEnd(bodyA: SKPhysicsBody, bodyB: SKPhysicsBody) {
        let categories = bodyA.categoryBitMask | bodyB.categoryBitMask
        
        if categories == (PhysicsCategory.player | PhysicsCategory.ground) ||
           categories == (PhysicsCategory.player | PhysicsCategory.platform) {
            player.leftGround()
        }
        
        if categories == (PhysicsCategory.player | PhysicsCategory.button) {
            if let button = (bodyA.node as? InteractiveButton) ?? (bodyB.node as? InteractiveButton) {
                button.entityExited(id: "player")
            }
        }
        
        if categories == (PhysicsCategory.ghost | PhysicsCategory.button) {
            if let button = (bodyA.node as? InteractiveButton) ?? (bodyB.node as? InteractiveButton),
               let ghost = (bodyA.node as? EchoGhost) ?? (bodyB.node as? EchoGhost) {
                button.entityExited(id: "ghost_\(ghost.hash)")
            }
        }
    }
}

extension GameplayScene: InteractiveButtonDelegate {
    
    func buttonStateChanged(_ button: InteractiveButton, isPressed: Bool) {
        for door in doors {
            if isPressed {
                door.buttonActivated(id: button.buttonId)
            } else {
                door.buttonDeactivated(id: button.buttonId)
            }
        }
        
        for mechanism in mechanisms {
            if mechanism.shouldRespondToButton(id: button.buttonId) {
                if isPressed {
                    mechanism.activate()
                } else {
                    mechanism.deactivate()
                }
            }
        }
    }
}

extension GameplayScene: DoorDelegate {
    
    func playerEnteredDoor(_ door: Door) {
        completeLevel()
    }
}

extension GameplayScene: TimelineControllerDelegate {
    
    func timelineDidUpdate(currentTime: TimeInterval) {
    }
    
    func timelineDidComplete() {
        stopPlayback()
    }
}
