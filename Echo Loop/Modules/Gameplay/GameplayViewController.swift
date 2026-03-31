import UIKit
import SpriteKit

final class GameplayViewController: UIViewController {
    
    private let viewModel: GameplayViewModel
    private var skView: SKView!
    private var gameplayScene: GameplayScene!
    
    init(viewModel: GameplayViewModel) {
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
        
        guard let levelData = viewModel.levelData else {
            navigationController?.popViewController(animated: true)
            return
        }
        
        gameplayScene = GameplayScene(size: view.bounds.size)
        gameplayScene.scaleMode = .resizeFill
        gameplayScene.configure(with: levelData)
        gameplayScene.gameDelegate = self
        
        skView.presentScene(gameplayScene)
        skView.ignoresSiblingOrder = true
    }
    
    private func setupBindings() {
        viewModel.onLevelCompleted = { [weak self] levelId, echoCount, completionTime, stars in
            self?.showLevelCompleteAlert(levelId: levelId, echoCount: echoCount, completionTime: completionTime, stars: stars)
        }
        
        viewModel.onExitRequested = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }
    
    private func showLevelCompleteAlert(levelId: Int, echoCount: Int, completionTime: TimeInterval, stars: Int) {
        let timeString = String(format: "%.1f", completionTime)
        let starsString = String(repeating: "⭐", count: stars) + String(repeating: "☆", count: 3 - stars)
        
        let alert = UIAlertController(
            title: "Level Complete! \(starsString)",
            message: "Time: \(timeString)s\nEchoes used: \(echoCount)",
            preferredStyle: .alert
        )
        
        if viewModel.hasNextLevel() {
            alert.addAction(UIAlertAction(title: "Next Level", style: .default) { [weak self] _ in
                self?.navigateToNextLevel()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Level Select", style: .cancel) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    private func navigateToNextLevel() {
        let nextLevelId = viewModel.getNextLevelId()
        let nextViewModel = GameplayViewModel(levelId: nextLevelId)
        let nextVC = GameplayViewController(viewModel: nextViewModel)
        
        var viewControllers = navigationController?.viewControllers ?? []
        viewControllers.removeLast()
        viewControllers.append(nextVC)
        navigationController?.setViewControllers(viewControllers, animated: true)
    }
    
    private func restartLevel() {
        guard let levelData = viewModel.levelData else { return }
        
        let newScene = GameplayScene(size: skView.bounds.size)
        newScene.scaleMode = .resizeFill
        newScene.configure(with: levelData)
        newScene.gameDelegate = self
        gameplayScene = newScene
        
        skView.presentScene(newScene, transition: SKTransition.fade(withDuration: 0.3))
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }
    
    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension GameplayViewController: GameplaySceneDelegate {
    
    func gameplayDidComplete(levelId: Int, echoCount: Int, completionTime: TimeInterval) {
        viewModel.completeLevel(echoCount: echoCount, completionTime: completionTime)
    }
    
    func gameplayDidRequestPause() {
    }
    
    func gameplayDidRequestRestart() {
        restartLevel()
    }
    
    func gameplayDidRequestExit() {
        viewModel.requestExit()
    }
}
