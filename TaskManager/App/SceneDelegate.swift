import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    // MARK: Window

    var window: UIWindow?

    // MARK: UIWindowSceneDelegate

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        
        let appWindow = UIWindow(windowScene: windowScene)
        appWindow.rootViewController = TaskListViewController()
        AppThemePreferences.applySavedTheme(to: appWindow)
        window = appWindow
        appWindow.makeKeyAndVisible()
    }
}
