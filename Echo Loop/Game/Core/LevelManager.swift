import SpriteKit

final class LevelManager {
    
    static let shared = LevelManager()
    
    private var levels: [Int: LevelData] = [:]
    private(set) var currentLevelId: Int = 1
    
    private init() {
        loadAllLevels()
    }
    
    private func loadAllLevels() {
        levels[1] = createLevel1()
        levels[2] = createLevel2()
        levels[3] = createLevel3()
        levels[4] = createLevel4()
        levels[5] = createLevel5()
    }
    
    func getLevel(_ id: Int) -> LevelData? {
        levels[id]
    }
    
    func setCurrentLevel(_ id: Int) {
        currentLevelId = id
    }
    
    func getCurrentLevel() -> LevelData? {
        levels[currentLevelId]
    }
    
    func getTotalLevelCount() -> Int {
        levels.count
    }
    
    private func createLevel1() -> LevelData {
        LevelData(
            id: 1,
            name: "First Steps",
            playerSpawn: CGPoint(x: 50, y: 20),
            buttons: [],
            enemies: [],
            mechanisms: [],
            platforms: [],
            doors: [
                DoorConfig(id: 1, position: CGPoint(x: 350, y: 20), requiredButtons: [])
            ],
            maxEchos: 0,
            tutorialText: "Move to the exit door",
            targetTime3Stars: 5.0,
            targetTime2Stars: 10.0
        )
    }
    
    private func createLevel2() -> LevelData {
        LevelData(
            id: 2,
            name: "Echo Introduction",
            playerSpawn: CGPoint(x: 50, y: 20),
            buttons: [
                ButtonConfig(id: 1, position: CGPoint(x: 150, y: 10))
            ],
            enemies: [],
            mechanisms: [],
            platforms: [],
            doors: [
                DoorConfig(id: 1, position: CGPoint(x: 350, y: 20), requiredButtons: [1])
            ],
            maxEchos: 1,
            tutorialText: "Record yourself on the button, then reach the door",
            targetTime3Stars: 15.0,
            targetTime2Stars: 25.0
        )
    }
    
    private func createLevel3() -> LevelData {
        LevelData(
            id: 3,
            name: "Double Trigger",
            playerSpawn: CGPoint(x: 50, y: 20),
            buttons: [
                ButtonConfig(id: 1, position: CGPoint(x: 100, y: 10)),
                ButtonConfig(id: 2, position: CGPoint(x: 250, y: 10))
            ],
            enemies: [],
            mechanisms: [],
            platforms: [],
            doors: [
                DoorConfig(id: 1, position: CGPoint(x: 350, y: 20), requiredButtons: [1, 2])
            ],
            maxEchos: 2,
            tutorialText: "Both buttons must be pressed simultaneously",
            targetTime3Stars: 20.0,
            targetTime2Stars: 35.0
        )
    }
    
    private func createLevel4() -> LevelData {
        LevelData(
            id: 4,
            name: "Distraction",
            playerSpawn: CGPoint(x: 50, y: 20),
            buttons: [
                ButtonConfig(id: 1, position: CGPoint(x: 200, y: 10))
            ],
            enemies: [
                EnemyConfig(position: CGPoint(x: 250, y: 40), waypoints: [CGPoint(x: 180, y: 40), CGPoint(x: 320, y: 40)])
            ],
            mechanisms: [],
            platforms: [],
            doors: [
                DoorConfig(id: 1, position: CGPoint(x: 350, y: 20), requiredButtons: [1])
            ],
            maxEchos: 2,
            tutorialText: "Use an echo to distract the enemy",
            targetTime3Stars: 25.0,
            targetTime2Stars: 40.0
        )
    }
    
    private func createLevel5() -> LevelData {
        LevelData(
            id: 5,
            name: "Moving Platform",
            playerSpawn: CGPoint(x: 50, y: 20),
            buttons: [
                ButtonConfig(id: 1, position: CGPoint(x: 100, y: 10)),
                ButtonConfig(id: 2, position: CGPoint(x: 300, y: 150))
            ],
            enemies: [],
            mechanisms: [
                MechanismConfig(
                    id: 1,
                    type: "movingPlatform",
                    position: CGPoint(x: 180, y: 100),
                    endPosition: CGPoint(x: 280, y: 100),
                    connectedButtons: [1]
                )
            ],
            platforms: [
                PlatformConfig(position: CGPoint(x: 320, y: 130), size: CGSize(width: 80, height: 20))
            ],
            doors: [
                DoorConfig(id: 1, position: CGPoint(x: 350, y: 160), requiredButtons: [2])
            ],
            maxEchos: 2,
            tutorialText: "Activate the platform and reach the upper button",
            targetTime3Stars: 30.0,
            targetTime2Stars: 50.0
        )
    }
}
