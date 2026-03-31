import Foundation

final class GameplayViewModel {
    
    var onLevelCompleted: ((Int, Int, TimeInterval, Int) -> Void)?
    var onExitRequested: (() -> Void)?
    var onRestartRequested: (() -> Void)?
    
    private let levelId: Int
    private let levelManager = LevelManager.shared
    private let progressManager = LevelProgressManager.shared
    
    var levelData: LevelData? {
        levelManager.getLevel(levelId)
    }
    
    init(levelId: Int) {
        self.levelId = levelId
        levelManager.setCurrentLevel(levelId)
    }
    
    func completeLevel(echoCount: Int, completionTime: TimeInterval) {
        progressManager.completeLevel(levelId, echoCount: echoCount, completionTime: completionTime)
        
        var stars = 1
        if let data = levelData {
            stars = progressManager.getStarRating(for: levelId, levelData: data)
        }
        
        onLevelCompleted?(levelId, echoCount, completionTime, stars)
    }
    
    func requestExit() {
        onExitRequested?()
    }
    
    func requestRestart() {
        onRestartRequested?()
    }
    
    func hasNextLevel() -> Bool {
        levelManager.getLevel(levelId + 1) != nil
    }
    
    func getNextLevelId() -> Int {
        levelId + 1
    }
}
