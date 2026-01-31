//
//  CategoryVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class CategoryListVC: PRScreenLoadingVC {
    
    nonisolated enum Section { case main }
    
    var categoryArray: [CategoryList] = []
    var collectionView: UICollectionView!
    var dataSource: UICollectionViewDiffableDataSource<Section, CategoryList>!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewController()
        configureCollectionView()
        getCategoryList()
        configureDataSource()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        updateData(on: categoryArray)
    }
    
    private func configureViewController() {
        view.backgroundColor = .systemBackground
//        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.backgroundColor = .systemBackground
        let profileButton = UIBarButtonItem(image: SFSymbols.profile, style: .plain, target: self, action: #selector(profileButtonTapped))
        profileButton.tintColor = .label
        navigationItem.rightBarButtonItem = profileButton
    }
    
    private func configureCollectionView() {
        collectionView = UICollectionView(frame: view.safeAreaLayoutGuide.layoutFrame, collectionViewLayout: UIHelper.createTwoColumnFlowLayout(in: view))
        collectionView.backgroundColor = .clear
        view.addSubview(collectionView)
        collectionView.delegate = self
        collectionView.backgroundColor = .systemBackground
        collectionView.register(CategoryCell.self, forCellWithReuseIdentifier: CategoryCell.reuseID)
    }
    
    func getCategoryList() {
        showLoadingView()
        NetworkManager.shared.getCategoryList() { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let categories):
                self.categoryArray.append(contentsOf: categories)
                if self.categoryArray.isEmpty {
                    let message = "No Categories available, please try again later! 🙁"
                    DispatchQueue.main.async {
                        self.showEmptyStateView(with: message, in: self.view)
                    }
                }
                self.updateData(on: self.categoryArray)
                self.dismissLoadingView()
            case .failure(let error):
                presentPRAlert(title: "Something went wrong!", message: error.rawValue, showOk: true)
            }
        }
    }

    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, CategoryList> (collectionView: collectionView, cellProvider: { (collectionView, indexPath, category) -> UICollectionViewCell? in
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CategoryCell.reuseID, for: indexPath) as! CategoryCell
            cell.set(category: category)
            return cell
        })
    }

    func updateData(on categories: [CategoryList]) {
        var snapShot = NSDiffableDataSourceSnapshot<Section, CategoryList>()
        snapShot.appendSections([.main])
        snapShot.appendItems(categories)
        DispatchQueue.main.async {
            self.dataSource.apply(snapShot, animatingDifferences: true)
        }
    }
    
    @objc private func profileButtonTapped() {
        let profile = ProfileVC()
        navigationController?.pushViewController(profile, animated: true)
    }
}

extension CategoryListVC: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let category = categoryArray[indexPath.item]
        let productListVC = CategoryProductListVC(categoryName: category.name, urlString: category.url)
        navigationController?.pushViewController(productListVC, animated: true)
    }
}
