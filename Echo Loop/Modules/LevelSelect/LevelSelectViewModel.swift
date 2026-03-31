import Foundation

final class LevelSelectViewModel {
    
    var onLevelSelected: ((Int) -> Void)?
    var onBackTapped: (() -> Void)?
    
    private let levelManager = LevelManager.shared
    private let progressManager = LevelProgressManager.shared
    
    var totalLevels: Int {
        levelManager.getTotalLevelCount()
    }
    
    func selectLevel(_ levelId: Int) {
        guard progressManager.isLevelUnlocked(levelId) else { return }
        levelManager.setCurrentLevel(levelId)
        onLevelSelected?(levelId)
    }
    
    func backTapped() {
        onBackTapped?()
    }
    
    func isLevelUnlocked(_ levelId: Int) -> Bool {
        progressManager.isLevelUnlocked(levelId)
    }
    
    func getLevelProgress(_ levelId: Int) -> LevelProgress? {
        progressManager.getProgress(for: levelId)
    }
}
