//
//  CartVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class CartListVC: PRScreenLoadingVC {
    
    var cartItems: [ProductList] = []
    var quantities: [Int: Int] = [:]
    private let tableView = UITableView()
    private let checkoutButton = UIButton(type: .system)
    private let totalLabel = UILabel()
    private let checkoutLabel = UILabel()
    private let checkoutStack = UIStackView()
    var emptystateView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewController()
        configureTableView()
        configureAndLayoutCheckoutButton()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        retrieveCartItems()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        if self.cartItems.isEmpty {
            emptystateView.removeFromSuperview()
        }
    }
    
    private func configureViewController() {
        view.backgroundColor = .systemBackground
//        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.backgroundColor = .secondarySystemBackground
        let profileButton = UIBarButtonItem(image: SFSymbols.profile, style: .plain, target: self, action: #selector(profileButtonTapped))
        profileButton.tintColor = .label
        navigationItem.rightBarButtonItem = profileButton
    }
    
    private func configureTableView() {
        view.addSubview(tableView)
        tableView.frame = view.bounds
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.register(CartProductsCell.self, forCellReuseIdentifier: CartProductsCell.reuseID)
    }
    
    private func configureAndLayoutCheckoutButton() {
        checkoutButton.translatesAutoresizingMaskIntoConstraints = false
        checkoutStack.translatesAutoresizingMaskIntoConstraints = false
        checkoutButton.backgroundColor = .systemGreen
        checkoutButton.layer.cornerRadius = 14
        checkoutButton.clipsToBounds = true
        checkoutButton.addTarget(self, action: #selector(checkoutTapped), for: .touchUpInside)
        
        totalLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        totalLabel.textColor = .white
        totalLabel.text = "Total: $0.00"
        
        checkoutLabel.font = .systemFont(ofSize: 17, weight: .bold)
        checkoutLabel.textColor = .white
        checkoutLabel.text = "CheckOut ▶︎"
        
        checkoutStack.axis = .horizontal
        checkoutStack.alignment = .center
        checkoutStack.addArrangedSubview(totalLabel)
        checkoutStack.addArrangedSubview(UIView())
        checkoutStack.addArrangedSubview(checkoutLabel)
        checkoutButton.addSubview(checkoutStack)
        view.addSubview(checkoutButton)
        
        NSLayoutConstraint.activate([
            checkoutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            checkoutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            checkoutButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            checkoutButton.heightAnchor.constraint(equalToConstant: 52),

            checkoutStack.leadingAnchor.constraint(equalTo: checkoutButton.leadingAnchor, constant: 16),
            checkoutStack.trailingAnchor.constraint(equalTo: checkoutButton.trailingAnchor, constant: -16),
            checkoutStack.topAnchor.constraint(equalTo: checkoutButton.topAnchor),
            checkoutStack.bottomAnchor.constraint(equalTo: checkoutButton.bottomAnchor)
        ])
        tableView.contentInset.bottom = 80
    }
    
    private func retrieveCartItems() {
        PersistenceManager.retrieveCartItems { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let items):
                self.cartItems = items
                if self.cartItems.isEmpty {
                    emptystateView = self.getEmptyStateView(with: "Your cart is empty,\nPlease Add some items 🛒", in: self.view)
                    view.addSubview(emptystateView)
                    return
                }
                for item in items {
                    if self.quantities[item.id] == nil {
                        self.quantities[item.id] = 1
                    }
                }
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                    self.updateTotalPrice()
                }
            case .failure(let error):
                presentPRAlert(title: "Something went wrong!", message: error.rawValue, showOk: true)
            }
        }
    }
    
    private func updateTotalPrice() {
        var total: Double = 0
        for product in cartItems {
            let qty = quantities[product.id] ?? 1
            total += product.price * Double(qty)
        }
        totalLabel.text = "Total: $\(String(format: "%.2f", total))"
    }
    
    @objc func profileButtonTapped() {
        let profile = ProfileVC()
        navigationController?.pushViewController(profile, animated: true)
    }
    
    @objc func checkoutTapped() {
    }
}

extension CartListVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cartItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CartProductsCell.reuseID, for: indexPath) as! CartProductsCell
        let product = cartItems[indexPath.row]
        let qty = quantities[product.id] ?? 1
        cell.delegate = self
        cell.set(productDetails: product, qty: qty)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        120
    }
}

extension CartListVC: CartProductsCellDelegate {
    func cartCell(_ cell: CartProductsCell, didUpdateQuantity qty: Int) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let product = cartItems[indexPath.row]
        quantities[product.id] = qty
        updateTotalPrice()
    }
    
    func cartCellDidTapDelete(_ cell: CartProductsCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let product = cartItems[indexPath.row]
        PersistenceManager.updateWith(product: product, actionType: .remove) { [weak self] error in
            guard let self else { return }
            DispatchQueue.main.async {
                if let error {
                    self.presentPRAlert(title: "Unable to remove!", message: error.rawValue, showOk: true)
                    return
                }
                self.cartItems.remove(at: indexPath.row)
                self.quantities[product.id] = nil
                self.tableView.deleteRows(at: [indexPath], with: .left)
                self.updateTotalPrice()
                if self.cartItems.isEmpty {
                    self.emptystateView = self.getEmptyStateView(with: "Your cart is empty,\nPlease Add some items 🛒", in: self.view)
                    self.view.addSubview(self.emptystateView)
                    return
                }
            }
        }
    }
    
    func cartCellDidTapImage(_ cell: CartProductsCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let product = cartItems[indexPath.row]
        let detailsVC = ProductDetailsVC(productList: product)
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}
