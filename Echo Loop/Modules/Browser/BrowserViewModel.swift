import UIKit
import StoreKit

final class BrowserViewModel {
    
    let destination: String
    let shouldRequestReview: Bool
    
    init(destination: String, shouldRequestReview: Bool) {
        self.destination = destination
        self.shouldRequestReview = shouldRequestReview
    }
    
    func requestReviewIfNeeded(from viewController: UIViewController) {
        guard shouldRequestReview else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak viewController] in
            guard let scene = viewController?.view.window?.windowScene else { return }
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}
