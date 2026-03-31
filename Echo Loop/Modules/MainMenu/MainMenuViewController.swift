import UIKit
import SpriteKit

final class MainMenuViewController: UIViewController {
    
    private let viewModel: MainMenuViewModel
    private var skView: SKView!
    private var menuScene: MainMenuScene!
    
    init(viewModel: MainMenuViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupSKView()
        setupBindings()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        OrientationManager.shared.allowAllOrientations = false
        OrientationManager.shared.requestOrientationUpdate(for: self)
    }
    
    private func setupSKView() {
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)
        
        menuScene = MainMenuScene(size: view.bounds.size)
        menuScene.scaleMode = .resizeFill
        menuScene.menuDelegate = self
        
        skView.presentScene(menuScene)
        skView.ignoresSiblingOrder = true
    }
    
    private func setupBindings() {
        viewModel.onPlayTapped = { [weak self] in
            self?.navigateToLevelSelect()
        }
        
        viewModel.onSettingsTapped = { [weak self] in
            self?.showSettings()
        }
        
        viewModel.onStatisticsTapped = { [weak self] in
            self?.showStatistics()
        }
    }
    
    private func navigateToLevelSelect() {
        let levelSelectVM = LevelSelectViewModel()
        let levelSelectVC = LevelSelectViewController(viewModel: levelSelectVM)
        navigationController?.pushViewController(levelSelectVC, animated: true)
    }
    
    private func showSettings() {
        let settingsVC = SettingsViewController()
        settingsVC.modalPresentationStyle = .fullScreen
        present(settingsVC, animated: true)
    }
    
    private func showStatistics() {
        let statisticsVC = StatisticsViewController()
        statisticsVC.modalPresentationStyle = .fullScreen
        present(statisticsVC, animated: true)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }
    
    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension MainMenuViewController: MainMenuSceneDelegate {
    
    func mainMenuDidTapPlay() {
        viewModel.playButtonTapped()
    }
    
    func mainMenuDidTapSettings() {
        viewModel.settingsButtonTapped()
    }
    
    func mainMenuDidTapStatistics() {
        viewModel.statisticsButtonTapped()
    }
}
