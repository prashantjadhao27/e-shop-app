//
//  ProductDetailsVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 28/12/25.
//

import UIKit

class ProductDetailsVC: PRScreenLoadingVC {
    
    var productDetailsList: ProductList!
    var isInGoToCartState: Bool = false
    var imagesArray: [String] = []
    let scrollView = UIScrollView()
    let contentView = UIView()
    let productImageView = PRPageControlView(frame: .zero)
    let productBrandLabel = PRBrandLabel(fontSize: 18)
    let productTitleLabel = PRTitleLabel(textAlignment: .left, fontSize: 20)
    let productPriceLabel = PRPriceLabel(fontSize: 22)
    let productDiscountPriceLabel = PRSecondaryTitleLabel(textAlignment: .left, fontSize: 12)
    let productDescriptionLabel = PRDescriptionLabel(textAlignment: .left, fontSize: 16)
    let addToCartButton = PRAddToCartButton(title: "Add to Cart")
    
    init(productList: ProductList) {
        super.init(nibName: nil, bundle: nil)
        self.productDetailsList = productList
        title = "Details"
        hidesBottomBarWhenPushed = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewController()
        configureScrollView()
        layoutUI()
        addData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationItem.largeTitleDisplayMode = .never
    }
    
    private func configureViewController() {
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.backgroundColor = .secondarySystemBackground
        addToCartButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        retrieveCartItems()
    }
    
    func configureScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.pinToEdges(of: view)
        contentView.pinToEdges(of: scrollView)
        
        NSLayoutConstraint.activate([
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.heightAnchor.constraint(equalToConstant: 730)
        ])
    }
    
    func layoutUI() {
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(productImageView)
        contentView.addSubview(productBrandLabel)
        contentView.addSubview(productTitleLabel)
        contentView.addSubview(productPriceLabel)
        contentView.addSubview(productDiscountPriceLabel)
        contentView.addSubview(productDescriptionLabel)
        contentView.addSubview(addToCartButton)
        
        NSLayoutConstraint.activate([
            productImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 15),
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 15),
            productImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            productImageView.heightAnchor.constraint(equalToConstant: 280),

            productBrandLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 15),
            productBrandLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor),
            productBrandLabel.widthAnchor.constraint(equalTo: productImageView.widthAnchor),
            productBrandLabel.heightAnchor.constraint(equalToConstant: 22),
            
            productTitleLabel.topAnchor.constraint(equalTo: productBrandLabel.bottomAnchor),
            productTitleLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor),
            productTitleLabel.widthAnchor.constraint(equalTo: productImageView.widthAnchor),
            productTitleLabel.heightAnchor.constraint(equalToConstant: 22),

            productPriceLabel.topAnchor.constraint(equalTo: productTitleLabel.bottomAnchor, constant: 5),
            productPriceLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor),
            productPriceLabel.heightAnchor.constraint(equalToConstant: 22),
            
            productDiscountPriceLabel.topAnchor.constraint(equalTo: productTitleLabel.bottomAnchor, constant: 5),
            productDiscountPriceLabel.leadingAnchor.constraint(equalTo:  productPriceLabel.trailingAnchor),
            productDiscountPriceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            productDiscountPriceLabel.heightAnchor.constraint(equalToConstant: 22),
            
            productDescriptionLabel.topAnchor.constraint(equalTo: productPriceLabel.bottomAnchor, constant: 15),
            productDescriptionLabel.leadingAnchor.constraint(equalTo:  productImageView.leadingAnchor),
            productDescriptionLabel.widthAnchor.constraint(equalTo: productImageView.widthAnchor),
            
            addToCartButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 15),
            addToCartButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            addToCartButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            addToCartButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    func addData() {
        productImageView.configure(with: productDetailsList.images)
        productBrandLabel.text = productDetailsList.brand
        productTitleLabel.text = productDetailsList.title
        productPriceLabel.text = "$\(productDetailsList.price)"
        let originalPrice = productDetailsList.price / (1 - productDetailsList.discountPercentage / 100)
        let discountLessPrice = String(format: "%.2f", originalPrice)
        let attributes: [NSAttributedString.Key: Any] = [
            .strikethroughStyle: NSUnderlineStyle.single.rawValue
        ]
        let attributedText = NSAttributedString(string: "$\(discountLessPrice)", attributes: attributes)
        productDiscountPriceLabel.attributedText = attributedText
        productDescriptionLabel.text = productDetailsList.description
    }
    
    private func retrieveCartItems() {
        PersistenceManager.retrieveCartItems { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let cartList):
                if cartList.isEmpty {
                    isInGoToCartState = false
                    self.addToCartButton.updateTitle(inCart: isInGoToCartState)
                } else {
                    for item in cartList {
                        if productDetailsList.id == item.id {
                            isInGoToCartState = true
                            self.addToCartButton.updateTitle(inCart: isInGoToCartState)
                            return
                        }
                    }
                    isInGoToCartState = false
                    self.addToCartButton.updateTitle(inCart: isInGoToCartState)
                }
            case .failure(let error):
                presentPRAlert(title: "Something went wrong!", message: error.rawValue, showOk: true)
            }
        }
    }
    
    @objc private func addToCartTapped() {
        if !isInGoToCartState {
            PersistenceManager.updateWith(product: productDetailsList, actionType: .add) { [weak self] error in
                guard let self else { return }
                DispatchQueue.main.async {
                    if let error {
                        self.presentPRAlert(title: "Already in Cart!", message: error.rawValue, showOk: true)
                        self.isInGoToCartState = true
                        self.addToCartButton.updateTitle(inCart: self.isInGoToCartState)
                        return
                    }
                    self.isInGoToCartState = true
                    self.addToCartButton.updateTitle(inCart: self.isInGoToCartState)
                }
            }
            return
        }
        navigationController?.popViewController(animated: true)
        guard let tabBarController = tabBarController else { return }
        let cartTabIndex = 3
        tabBarController.selectedIndex = cartTabIndex
        if let cartNav = tabBarController.viewControllers?[cartTabIndex] as? UINavigationController {
            cartNav.popToRootViewController(animated: false)
        }
    }
    
    @objc func dismissVC() {
        dismiss(animated: true)
    }
}
