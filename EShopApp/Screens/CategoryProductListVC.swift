//
//  CategoryProductListVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 24/12/25.
//

import UIKit

class CategoryProductListVC: PRScreenLoadingVC {
    
    nonisolated enum Section { case main }
    
    var categoryName: String!
    var urlString: String!
    var isSearching = false
    var productListArray: [ProductList] = []
    var filteredProductListArray: [ProductList] = []
    var collectionView: UICollectionView!
    var dataSource: UICollectionViewDiffableDataSource<Section, ProductList>!
    var searchController: UISearchController!
    
    init(categoryName: String, urlString: String) {
        super.init(nibName: nil, bundle: nil)
        self.categoryName = categoryName
        self.urlString = urlString
        title = categoryName
        hidesBottomBarWhenPushed = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewController()
        configureSearchController()
        configureCollectionView()
        getProductsList(url: urlString)
        cofigureDataSource()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        if let searchBar = navigationItem.searchController?.searchBar {
            searchBar.text = nil
        }
        searchController?.isActive = false
        isSearching = false
        updateData(on: productListArray)
    }
    
    private func configureViewController() {
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.backgroundColor = .secondarySystemBackground
        let profileButton = UIBarButtonItem(image: SFSymbols.profile, style: .plain, target: self, action: #selector(profileButtonTapped))
        profileButton.tintColor = .label
        navigationItem.rightBarButtonItem = profileButton
    }
    
    private func configureSearchController() {
        searchController = UISearchController()
        searchController.searchResultsUpdater = self
        searchController.searchBar.placeholder = "Search products"
        searchController.obscuresBackgroundDuringPresentation = false
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }
    
    private func configureCollectionView() {
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: UIHelper.createTwoColumnFlowLayout(in: view))
        view.addSubview(collectionView)
        collectionView.delegate = self
        collectionView.backgroundColor = .systemBackground
        collectionView.register(ProductCell.self, forCellWithReuseIdentifier: ProductCell.reuseID)
    }
    
    func getProductsList(url: String) {
        showLoadingView()
        NetworkManager.shared.getProductList(from: url) { [weak self] result in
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
                presentPRAlert(title: "Something went wrong!", message: error.rawValue, showOk: true)
            }
        }
    }
    
    private func cofigureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, ProductList> (collectionView: collectionView, cellProvider: { (collectionView, indexPath, product) -> UICollectionViewCell? in
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ProductCell.reuseID, for: indexPath) as! ProductCell
            cell.set(product: product)
            return cell
        })
    }
    
    func updateData(on products: [ProductList]) {
        var snapShot = NSDiffableDataSourceSnapshot<Section, ProductList>()
        snapShot.appendSections([.main])
        snapShot.appendItems(products)
        DispatchQueue.main.async {
            self.dataSource.apply(snapShot, animatingDifferences: true)
        }
    }
    
    @objc private func profileButtonTapped() {
        let profile = ProfileVC()
        navigationController?.pushViewController(profile, animated: true)
    }
}

extension CategoryProductListVC: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let activeArray = isSearching ? filteredProductListArray : productListArray
        let product = activeArray[indexPath.item]
        let detailsVC = ProductDetailsVC(productList: product)
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}

extension CategoryProductListVC: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let filter = searchController.searchBar.text, !filter.isEmpty else {
            filteredProductListArray.removeAll()
            updateData(on: productListArray)
            isSearching = false
            return
        }
        isSearching = true
        filteredProductListArray = productListArray.filter { $0.title.lowercased().contains(filter.lowercased()) }
        updateData(on: filteredProductListArray)
    }
}
