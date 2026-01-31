//
//  PRTabBarController.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class PRTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        configureTabBar()
        viewControllers = [createHomeNavigationController(), createSearchNavigationController(), createCategoryNavigationController(), createCartNavigationController()]
    }
    
    func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .secondarySystemBackground
        appearance.stackedLayoutAppearance.selected.iconColor = .systemGreen
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.label]
        appearance.stackedLayoutAppearance.normal.iconColor = .gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.gray]

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.backgroundColor = .secondarySystemBackground
    }
    
    func createHomeNavigationController() -> UINavigationController {
        let home = HomeVC()
        home.tabBarItem = UITabBarItem(title: "Home", image: SFSymbols.home, tag: 0)
        let homeNC = UINavigationController(rootViewController: home)
        return homeNC
    }
    
    func createSearchNavigationController() -> UINavigationController {
        let search = SearchVC()
        search.title = "Search"
        search.tabBarItem = UITabBarItem(title: "Search", image: SFSymbols.search, tag: 1)
        let searchNC = UINavigationController(rootViewController: search)
        return searchNC
    }
    
    func createCategoryNavigationController() -> UINavigationController {
        let category = CategoryListVC()
        category.title = "Category"
        category.tabBarItem = UITabBarItem(title: "Category", image: SFSymbols.category, tag: 2)
        let categoryNC = UINavigationController(rootViewController: category)
        return categoryNC
    }
    
    func createCartNavigationController() -> UINavigationController {
        let cart = CartListVC()
        cart.title = "Shopping Cart"
        cart.tabBarItem = UITabBarItem(title: "Cart", image: SFSymbols.cart, tag: 3)
        let cartNC = UINavigationController(rootViewController: cart)
        return cartNC
    }
}
