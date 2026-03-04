import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        let viewController = GameViewController()
        window?.rootViewController = viewController
        window?.makeKeyAndVisible()

        PersistenceManager.shared.loadData()

        return true
    }

    func applicationWillResignActive(_ application: UIApplication) {
        PersistenceManager.shared.saveData()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        PersistenceManager.shared.saveData()
    }

    func applicationWillTerminate(_ application: UIApplication) {
        PersistenceManager.shared.saveData()
    }
}
