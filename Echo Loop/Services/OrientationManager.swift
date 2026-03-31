import UIKit

final class OrientationManager {
    
    static let shared = OrientationManager()
    
    var allowAllOrientations: Bool = false
    
    private init() {}
    
    var supportedOrientations: UIInterfaceOrientationMask {
        allowAllOrientations ? .all : .portrait
    }
    
    func requestOrientationUpdate(for viewController: UIViewController) {
        guard #available(iOS 16.0, *) else { return }
        
        guard let windowScene = viewController.view.window?.windowScene else { return }
        
        let geometryPreferences = UIWindowScene.GeometryPreferences.iOS(
            interfaceOrientations: allowAllOrientations ? .all : .portrait
        )
        
        windowScene.requestGeometryUpdate(geometryPreferences) { _ in }
        viewController.setNeedsUpdateOfSupportedInterfaceOrientations()
    }
}
