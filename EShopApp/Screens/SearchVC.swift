//
//  SearchVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class SearchVC: PRScreenLoadingVC {
    
    var isSearching = false
    var productListArray: [ProductList] = []
    var filteredProductListArray: [ProductList] = []
    let searchContainerView = UIView()
    
    private lazy var mySearchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.backgroundColor = .secondarySystemFill
        searchBar.layer.cornerRadius = 10
        searchBar.clipsToBounds = true
        searchBar.searchTextField.backgroundColor = .systemBackground
        searchBar.searchTextField.layer.cornerRadius = 12
        searchBar.searchTextField.clipsToBounds = true
        searchBar.placeholder = "Search Products"
        searchBar.searchTextField.textColor = .label
        searchBar.searchBarStyle = .minimal
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        return searchBar
    }()
    
    private lazy var myFilterButton: UIButton = {
        let filterButton = UIButton(type: .system)
        filterButton.setImage(SFSymbols.slider, for: .normal)
        filterButton.tintColor = .label
        filterButton.backgroundColor = .systemBrown
        filterButton.layer.cornerRadius = 10
        filterButton.translatesAutoresizingMaskIntoConstraints = false
        return filterButton
    }()
    
    private lazy var myTableView: UITableView = {
        let tableView = UITableView()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureSearchBar()
        configureTableView()
        mySearchBar.delegate = self
        getProductsList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    private func configureSearchBar() {
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.backgroundColor = .secondarySystemBackground
        let containerView = searchContainerView
        searchContainerView.backgroundColor = .systemBackground
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)
        containerView.addSubview(mySearchBar)
        containerView.addSubview(myFilterButton)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 60),
            
            mySearchBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            mySearchBar.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            mySearchBar.trailingAnchor.constraint(equalTo: myFilterButton.leadingAnchor, constant: -12),
            
            myFilterButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            myFilterButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            myFilterButton.widthAnchor.constraint(equalToConstant: 44),
            myFilterButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func configureTableView() {
        view.addSubview(myTableView)
        myTableView.register(SearchProductCell.self, forCellReuseIdentifier: SearchProductCell.reuseID)
        
        NSLayoutConstraint.activate([
            myTableView.topAnchor.constraint(equalTo: searchContainerView.bottomAnchor),
            myTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            myTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            myTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    func getProductsList() {
        showLoadingView()
        NetworkManager.shared.getAllProductsList() { [weak self] result in
            guard let self else { return }
            self.dismissLoadingView()
            switch result {
            case .success(let products):
                self.productListArray.append(contentsOf: products)
                if self.productListArray.isEmpty {
                    let message = "No Products Available ! , please try again later ! 🙂"
                    DispatchQueue.main.async {
                        self.showEmptyStateView(with: message, in: self.view)
                        self.navigationItem.searchController = nil
                    }
                }
                self.updateData(on: self.productListArray)
            case .failure(let error):
                presentPRAlert(title: "Already in Cart!", message: error.rawValue, showOk: true)
            }
        }
    }
    
    func updateData(on products: [ProductList]) {
        self.productListArray = products
        DispatchQueue.main.async {
            self.myTableView.reloadData()
        }
    }
}

extension SearchVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        isSearching ? filteredProductListArray.count : productListArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SearchProductCell.reuseID, for: indexPath) as! SearchProductCell
        let activeArray = isSearching ? filteredProductListArray : productListArray
        cell.set(productDetails: activeArray[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        160
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let activeArray = isSearching ? filteredProductListArray : productListArray
        let product = activeArray[indexPath.item]
        let detailsVC = ProductDetailsVC(productList: product)
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}

extension SearchVC: UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        guard !searchText.isEmpty else {
            isSearching = false
            filteredProductListArray.removeAll()
            myTableView.reloadData()
            return
        }
        isSearching = true
        filteredProductListArray = productListArray.filter {
            if let brand = $0.brand {
                return $0.title.lowercased().contains(searchText.lowercased()) || brand.lowercased().contains(searchText.lowercased())
            }
            return $0.title.lowercased().contains(searchText.lowercased())
        }
        myTableView.reloadData()
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        isSearching = false
        filteredProductListArray.removeAll()
        searchBar.text = nil
        myTableView.reloadData()
        searchBar.resignFirstResponder()
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: true)
    }
}
