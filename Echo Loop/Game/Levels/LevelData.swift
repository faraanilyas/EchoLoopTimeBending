import CoreGraphics
import Foundation

struct ButtonConfig: Codable {
    let id: Int
    let position: CGPoint
}

struct EnemyConfig: Codable {
    let position: CGPoint
    let waypoints: [CGPoint]
}

struct MechanismConfig: Codable {
    let id: Int
    let type: String
    let position: CGPoint
    let endPosition: CGPoint?
    let connectedButtons: [Int]
}

struct PlatformConfig: Codable {
    let position: CGPoint
    let size: CGSize
}

struct DoorConfig: Codable {
    let id: Int
    let position: CGPoint
    let requiredButtons: [Int]
}

struct LevelData: Codable {
    let id: Int
    let name: String
    let playerSpawn: CGPoint
    let buttons: [ButtonConfig]
    let enemies: [EnemyConfig]
    let mechanisms: [MechanismConfig]
    let platforms: [PlatformConfig]
    let doors: [DoorConfig]
    let maxEchos: Int
    let tutorialText: String?
    let targetTime3Stars: TimeInterval
    let targetTime2Stars: TimeInterval
}
