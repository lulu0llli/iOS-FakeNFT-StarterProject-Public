import UIKit

final class TabBarController: UITabBarController {

    var servicesAssembly: ServicesAssembly!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTabBarAppearance()
        
        // 1. Вкладка Профиль
        let profileController = ProfileAssembly.assemble()
        let profileNavController = UINavigationController(rootViewController: profileController)
        profileNavController.tabBarItem = UITabBarItem(
            title: "Профиль",
            image: UIImage(named: "TabProfileNoActive")?.withRenderingMode(.alwaysOriginal),
            selectedImage: UIImage(named: "TabProfileActive")?.withRenderingMode(.alwaysOriginal)
        )
        
        // 2. Вкладка Каталог
        let catalogController = TestCatalogViewController(servicesAssembly: servicesAssembly)
        catalogController.tabBarItem = UITabBarItem(
            title: "Каталог",
            image: UIImage(named: "TabCatalogNoActive")?.withRenderingMode(.alwaysOriginal),
            selectedImage: UIImage(named: "TabCatalogActive")?.withRenderingMode(.alwaysOriginal)
        )
        
        // 3. Вкладка Корзина
        let cartController = CartViewController()
        cartController.tabBarItem = UITabBarItem(
            title: "Корзина",
            image: UIImage(named: "TabBasketNoActive")?.withRenderingMode(.alwaysOriginal),
            selectedImage: UIImage(named: "TabBasketActive")?.withRenderingMode(.alwaysOriginal)
        )
        
        // 4. Вкладка Статистика
        let statisticsController = StatisticsViewController()
        statisticsController.tabBarItem = UITabBarItem(
            title: "Статистика",
            image: UIImage(named: "TabStatsNoActive")?.withRenderingMode(.alwaysOriginal),
            selectedImage: UIImage(named: "TabStatsActive")?.withRenderingMode(.alwaysOriginal)
        )

        viewControllers = [profileNavController, catalogController, cartController, statisticsController]
        selectedIndex = 0
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        
        // Текст активной/неактивной вкладки (иконки теперь свои)
        let activeColor = UIColor(red: 10/255, green: 132/255, blue: 255/255, alpha: 1.0)
        let inactiveColor = UIColor(named: "YPBlack") ?? .black
        
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: inactiveColor]
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: activeColor]
        
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}
