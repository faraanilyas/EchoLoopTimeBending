import Foundation

struct LevelProgress: Codable {
    let levelId: Int
    var isCompleted: Bool
    var bestEchoCount: Int?
    var bestTime: TimeInterval?
    var isUnlocked: Bool
    var attempts: Int
    var totalEchosUsed: Int
    var completionCount: Int
    var firstCompletedDate: Date?
    
    init(levelId: Int, isCompleted: Bool = false, bestEchoCount: Int? = nil, isUnlocked: Bool = false) {
        self.levelId = levelId
        self.isCompleted = isCompleted
        self.bestEchoCount = bestEchoCount
        self.bestTime = nil
        self.isUnlocked = isUnlocked
        self.attempts = 0
        self.totalEchosUsed = 0
        self.completionCount = 0
        self.firstCompletedDate = nil
    }
}

struct OverallStatistics {
    let totalLevels: Int
    let completedLevels: Int
    let totalStars: Int
    let maxStars: Int
    let totalAttempts: Int
    let totalEchosUsed: Int
    let completionPercentage: Int
}

final class LevelProgressManager {
    
    static let shared = LevelProgressManager()
    
    private let defaults = UserDefaults.standard
    private let progressKey = "level_progress_data_v2"
    
    private var progressData: [Int: LevelProgress] = [:]
    
    private init() {
        loadProgress()
    }
    
    private func loadProgress() {
        guard let data = defaults.data(forKey: progressKey),
              let decoded = try? JSONDecoder().decode([Int: LevelProgress].self, from: data) else {
            initializeDefaultProgress()
            return
        }
        progressData = decoded
    }
    
    private func initializeDefaultProgress() {
        progressData[1] = LevelProgress(levelId: 1, isUnlocked: true)
        for i in 2...5 {
            progressData[i] = LevelProgress(levelId: i, isUnlocked: false)
        }
        saveProgress()
    }
    
    private func saveProgress() {
        guard let data = try? JSONEncoder().encode(progressData) else { return }
        defaults.set(data, forKey: progressKey)
    }
    
    func getProgress(for levelId: Int) -> LevelProgress? {
        progressData[levelId]
    }
    
    func isLevelUnlocked(_ levelId: Int) -> Bool {
        progressData[levelId]?.isUnlocked ?? false
    }
    
    func recordAttempt(_ levelId: Int, echosUsed: Int) {
        guard var progress = progressData[levelId] else { return }
        progress.attempts += 1
        progress.totalEchosUsed += echosUsed
        progressData[levelId] = progress
        saveProgress()
    }
    
    func completeLevel(_ levelId: Int, echoCount: Int, completionTime: TimeInterval) {
        guard var progress = progressData[levelId] else { return }
        
        progress.isCompleted = true
        progress.completionCount += 1
        
        if progress.firstCompletedDate == nil {
            progress.firstCompletedDate = Date()
        }
        
        if let best = progress.bestEchoCount {
            progress.bestEchoCount = min(best, echoCount)
        } else {
            progress.bestEchoCount = echoCount
        }
        
        if let best = progress.bestTime {
            progress.bestTime = min(best, completionTime)
        } else {
            progress.bestTime = completionTime
        }
        
        progressData[levelId] = progress
        
        let nextLevelId = levelId + 1
        if progressData[nextLevelId] != nil {
            progressData[nextLevelId]?.isUnlocked = true
        }
        
        saveProgress()
    }
    
    func getStarRating(for levelId: Int, levelData: LevelData) -> Int {
        guard let progress = progressData[levelId],
              let bestTime = progress.bestTime else { return 0 }
        
        if bestTime <= levelData.targetTime3Stars {
            return 3
        } else if bestTime <= levelData.targetTime2Stars {
            return 2
        } else {
            return 1
        }
    }
    
    func getOverallStatistics() -> OverallStatistics {
        let levelManager = LevelManager.shared
        let totalLevels = levelManager.getTotalLevelCount()
        
        var completedLevels = 0
        var totalStars = 0
        var totalAttempts = 0
        var totalEchosUsed = 0
        
        for i in 1...totalLevels {
            if let progress = progressData[i] {
                if progress.isCompleted {
                    completedLevels += 1
                    if let levelData = levelManager.getLevel(i) {
                        totalStars += getStarRating(for: i, levelData: levelData)
                    }
                }
                totalAttempts += progress.attempts
                totalEchosUsed += progress.totalEchosUsed
            }
        }
        
        let maxStars = totalLevels * 3
        let completionPercentage = totalLevels > 0 ? (completedLevels * 100) / totalLevels : 0
        
        return OverallStatistics(
            totalLevels: totalLevels,
            completedLevels: completedLevels,
            totalStars: totalStars,
            maxStars: maxStars,
            totalAttempts: totalAttempts,
            totalEchosUsed: totalEchosUsed,
            completionPercentage: completionPercentage
        )
    }
    
    func resetAllProgress() {
        progressData.removeAll()
        initializeDefaultProgress()
    }
}
