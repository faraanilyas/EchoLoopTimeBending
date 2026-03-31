import Foundation

final class MainMenuViewModel {
    
    var onPlayTapped: (() -> Void)?
    var onSettingsTapped: (() -> Void)?
    var onStatisticsTapped: (() -> Void)?
    
    func playButtonTapped() {
        onPlayTapped?()
    }
    
    func settingsButtonTapped() {
        onSettingsTapped?()
    }
    
    func statisticsButtonTapped() {
        onStatisticsTapped?()
    }
}
