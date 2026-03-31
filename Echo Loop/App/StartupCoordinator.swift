import UIKit

final class StartupCoordinator {
    
    private let window: UIWindow
    private let storageService = StorageService.shared
    private let networkService = NetworkService.shared
    
    init(window: UIWindow) {
        self.window = window
    }
    
    func start() {
        if let _ = storageService.getAccessKey(),
           let destination = storageService.getDestination() {
            let isFirstLaunch = storageService.isFirstLaunchWithKey()
            showBrowserScreen(destination: destination, shouldRequestReview: isFirstLaunch)
            storageService.markKeyUsed()
        } else {
            checkServerConfiguration()
        }
    }
    
    private func checkServerConfiguration() {
        showLoadingScreen()
        
        networkService.checkConfiguration { [weak self] result in
            switch result {
            case .success(let response):
                self?.handleConfigResponse(response)
            case .failure:
                self?.showGameScreen()
            }
        }
    }
    
    private func handleConfigResponse(_ response: ConfigResponse) {
        switch response {
        case .browser(let key, let destination):
            storageService.saveAccessKey(key)
            storageService.saveDestination(destination)
            showBrowserScreen(destination: destination, shouldRequestReview: false)
        case .game:
            showGameScreen()
        }
    }
    
    private func showLoadingScreen() {
        let loadingVC = LoadingViewController()
        window.rootViewController = loadingVC
        window.makeKeyAndVisible()
    }
    
    private func showBrowserScreen(destination: String, shouldRequestReview: Bool) {
        OrientationManager.shared.allowAllOrientations = true
        let viewModel = BrowserViewModel(destination: destination, shouldRequestReview: shouldRequestReview)
        let browserVC = BrowserViewController(viewModel: viewModel)
        window.rootViewController = browserVC
        window.makeKeyAndVisible()
    }
    
    private func showGameScreen() {
        OrientationManager.shared.allowAllOrientations = false
        let viewModel = MainMenuViewModel()
        let menuVC = MainMenuViewController(viewModel: viewModel)
        let navController = UINavigationController(rootViewController: menuVC)
        navController.isNavigationBarHidden = true
        window.rootViewController = navController
        window.makeKeyAndVisible()
    }
}
