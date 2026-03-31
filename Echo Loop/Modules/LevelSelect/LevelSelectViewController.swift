import UIKit
import SpriteKit

final class LevelSelectViewController: UIViewController {
    
    private let viewModel: LevelSelectViewModel
    private var skView: SKView!
    private var levelSelectScene: LevelSelectScene!
    
    init(viewModel: LevelSelectViewModel) {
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
        
        if let scene = skView.scene as? LevelSelectScene {
            scene.removeFromParent()
        }
        levelSelectScene = LevelSelectScene(size: view.bounds.size)
        levelSelectScene.scaleMode = .resizeFill
        levelSelectScene.levelDelegate = self
        skView.presentScene(levelSelectScene)
    }
    
    private func setupSKView() {
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)
        
        levelSelectScene = LevelSelectScene(size: view.bounds.size)
        levelSelectScene.scaleMode = .resizeFill
        levelSelectScene.levelDelegate = self
        
        skView.presentScene(levelSelectScene)
        skView.ignoresSiblingOrder = true
    }
    
    private func setupBindings() {
        viewModel.onLevelSelected = { [weak self] levelId in
            self?.navigateToGameplay(levelId: levelId)
        }
        
        viewModel.onBackTapped = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
    }
    
    private func navigateToGameplay(levelId: Int) {
        let gameplayVM = GameplayViewModel(levelId: levelId)
        let gameplayVC = GameplayViewController(viewModel: gameplayVM)
        navigationController?.pushViewController(gameplayVC, animated: true)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }
    
    override var prefersStatusBarHidden: Bool {
        true
    }
}

extension LevelSelectViewController: LevelSelectSceneDelegate {
    
    func levelSelectDidChooseLevel(_ levelId: Int) {
        viewModel.selectLevel(levelId)
    }
    
    func levelSelectDidTapBack() {
        viewModel.backTapped()
    }
}
