import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = WebViewController()
        window.backgroundColor = Theme.navy
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

enum Theme {
    /// Фірмовий темно-синій Key Legal Factors (#0f1f3d).
    static let navy = UIColor(red: 0x0f / 255.0, green: 0x1f / 255.0, blue: 0x3d / 255.0, alpha: 1)
    /// Кремовий фон сторінки (#faf8f3).
    static let cream = UIColor(red: 0xfa / 255.0, green: 0xf8 / 255.0, blue: 0xf3 / 255.0, alpha: 1)
    /// Золотий акцент (#c9a227).
    static let gold = UIColor(red: 0xc9 / 255.0, green: 0xa2 / 255.0, blue: 0x27 / 255.0, alpha: 1)
}
