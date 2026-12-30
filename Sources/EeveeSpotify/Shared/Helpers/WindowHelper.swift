import UIKit

struct WindowHelper {
    static let shared = WindowHelper()
    
    private init() {}

    // Scenes reconnect and replace their root controllers. Avoid both stale
    // roots and overlay windows (including the small karaoke button at +1).
    var window: UIWindow? {
        let active = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
            .flatMap(\.windows)
        // Older hosts may not supply a scene manifest.
        let candidates = active.isEmpty ? UIApplication.shared.windows : active
        let windows = candidates.filter { $0.windowLevel == .normal && !$0.isHidden && $0.rootViewController != nil }
        return windows.first(where: \.isKeyWindow) ?? windows.first
    }

    var topViewController: UIViewController? {
        guard var top = window?.rootViewController else { return nil }
        while let next = top.presentedViewController, !next.isBeingDismissed { top = next }
        return top
    }

    func present(_ viewController: UIViewController) {
        topViewController?.present(viewController, animated: true)
    }

    func findFirstSubview(_ regex: String, in view: UIView) -> UIView? {
        for subview in view.subviews {
            if NSStringFromClass(type(of: subview)) ~= regex {
                return subview
            }
            if let found = findFirstSubview(regex, in: subview) {
                return found
            }
        }
        
        return nil
    }

    func findFirstViewController(_ regex: String) -> UIViewController? {
        guard let rootView = window?.rootViewController?.view else { return nil }
        var result: UIViewController?
        
        func searchViews(_ view: UIView) {
            guard result == nil else { return }
            if let viewController = self.viewController(for: view) {
                if NSStringFromClass(type(of: viewController)) ~= regex {
                    result = viewController
                    return
                }    
            }

            for subview in view.subviews {
                searchViews(subview) 
            }
        }
        
        searchViews(rootView)
        return result
    }
    
    func dismissCurrentViewController() {
        window?.rootViewController?.dismiss(animated: true)
    }

    func overrideUserInterfaceStyle(_ style: UIUserInterfaceStyle) {
        window?.overrideUserInterfaceStyle = style
    }

    func viewController(for view: UIView) -> UIViewController? {
        var responder: UIResponder? = view
        while let nextResponder = responder?.next {
            if let viewController = nextResponder as? UIViewController {
                return viewController
            }
            responder = nextResponder
        }
        return nil
    }
}
