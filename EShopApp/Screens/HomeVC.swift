//
//  HomeVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class HomeVC: UIViewController {
    
    var productListArray: [ProductList] = []
    var mostRatedProductList: [ProductList] = []
    let mainTitleLabel = PRTitleLabel(textAlignment: .left, fontSize: 23)
    let saleImageView =  PRImageView(frame: .zero)
    let saleLabel = PRTitleLabel(textAlignment: .center, fontSize: 25)
    let sectionTitleLabel = PRTitleLabel(textAlignment: .left, fontSize: 20)
    private let popularContainerCard = UIView()
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureViewController()
        configureNavigationTitle()
        configureSaleImageView()
        configureSaleLabel()
        configurePopularContainerCard()
        configureSectionTitleLabel()
        configureHorizontalScrollView()
        getMostRatedProductList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.navigationBar.backgroundColor = .tertiarySystemFill
    }
    
    private func configureViewController() {
        view.backgroundColor = UIColor(red: 0.99, green: 0.44, blue: 0.42, alpha: 0.55)
        let profileButton = UIBarButtonItem(image: SFSymbols.profile, style: .plain, target: self, action: #selector(profileButtonTapped))
        profileButton.tintColor = .label
        navigationItem.rightBarButtonItem = profileButton
    }
    
    private func configureNavigationTitle() {
        mainTitleLabel.text = "Shop Now"
        mainTitleLabel.textColor = .label
        mainTitleLabel.isUserInteractionEnabled = false
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(mainTitleLabel)
        NSLayoutConstraint.activate([
            mainTitleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            mainTitleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        navigationItem.titleView = container
        navigationItem.titleView?.isUserInteractionEnabled = false
    }
    
    private func configureSaleImageView() {
        saleImageView.image = Images.sale
        view.addSubview(saleImageView)
        
        NSLayoutConstraint.activate([
            saleImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            saleImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saleImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saleImageView.heightAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    private func configureSaleLabel() {
        saleLabel.text = "50% OFF\nSpecial Offer"
        saleLabel.numberOfLines = 2
        view.addSubview(saleLabel)
        
        NSLayoutConstraint.activate([
            saleLabel.centerYAnchor.constraint(equalTo: saleImageView.centerYAnchor),
            saleLabel.centerXAnchor.constraint(equalTo: saleImageView.centerXAnchor),
            saleLabel.widthAnchor.constraint(equalToConstant: 200),
            saleLabel.heightAnchor.constraint(equalToConstant: 70)
        ])
    }
    
    private func configurePopularContainerCard() {
        popularContainerCard.backgroundColor = .blue.withAlphaComponent(0.3)
        popularContainerCard.layer.cornerRadius = 30
        popularContainerCard.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        popularContainerCard.clipsToBounds = true
        popularContainerCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(popularContainerCard)

        NSLayoutConstraint.activate([
            popularContainerCard.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            popularContainerCard.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            popularContainerCard.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            popularContainerCard.heightAnchor.constraint(equalToConstant: 360)
        ])
    }
    
    private func configureSectionTitleLabel() {
        sectionTitleLabel.text = "Most Popular"
        sectionTitleLabel.textColor = .label
        popularContainerCard.addSubview(sectionTitleLabel)

        NSLayoutConstraint.activate([
            sectionTitleLabel.topAnchor.constraint(equalTo: popularContainerCard.topAnchor, constant: 20),
            sectionTitleLabel.leadingAnchor.constraint(equalTo: popularContainerCard.leadingAnchor, constant: 20),
            sectionTitleLabel.trailingAnchor.constraint(equalTo: popularContainerCard.trailingAnchor, constant: -20),
            sectionTitleLabel.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    
    private func configureHorizontalScrollView() {
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        popularContainerCard.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: popularContainerCard.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: popularContainerCard.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: sectionTitleLabel.bottomAnchor, constant: 12),
            scrollView.bottomAnchor.constraint(equalTo: popularContainerCard.bottomAnchor)
        ])
        stackView.axis = .horizontal
        stackView.spacing = 20
        stackView.alignment = .center
        scrollView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 15),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -15),
            stackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
    }
    
    private func createCard(imageString: String, title: String, price: Double, index: Int) -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 20
        card.clipsToBounds = true
        card.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            card.widthAnchor.constraint(equalToConstant: 320),
            card.heightAnchor.constraint(equalToConstant: 280)
        ])
        let productImageView = PRProductImageView(frame: .zero)
        productImageView.contentMode = .scaleToFill
        productImageView.isUserInteractionEnabled = true
        productImageView.tag = index
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(productImageTapped))
        productImageView.addGestureRecognizer(tapGesture)
        card.addSubview(productImageView)

        NSLayoutConstraint.activate([
            productImageView.topAnchor.constraint(equalTo: card.topAnchor),
            productImageView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            productImageView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            productImageView.trailingAnchor.constraint(equalTo: card.trailingAnchor)
        ])
        NetworkManager.shared.downloadImage(from: imageString) { image in
            DispatchQueue.main.async { productImageView.image = image }
        }
        let infoCard = UIView()
        infoCard.backgroundColor = UIColor.white.withAlphaComponent(0.65)
        infoCard.layer.cornerRadius = 15
        infoCard.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(infoCard)

        NSLayoutConstraint.activate([
            infoCard.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 15),
            infoCard.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -15),
            infoCard.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -30),
            infoCard.heightAnchor.constraint(equalToConstant: 80)
        ])
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.numberOfLines = 3
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        let priceLabel = UILabel()
        priceLabel.text = "$\(price)"
        priceLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        priceLabel.textColor = .black
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        infoCard.addSubview(titleLabel)
        infoCard.addSubview(priceLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: infoCard.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: infoCard.leadingAnchor, constant: 15),
            titleLabel.widthAnchor.constraint(equalToConstant: 180),
            titleLabel.heightAnchor.constraint(equalToConstant: 60),

            priceLabel.centerYAnchor.constraint(equalTo: infoCard.centerYAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: infoCard.trailingAnchor, constant: -15)
        ])
        return card
    }
    
    func getMostRatedProductList() {
        NetworkManager.shared.getAllProductsList() { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let products):
                for item in products {
                    if item.rating > 4 && !item.tags.contains("meat") && !item.tags.contains("vegetables") && !item.tags.contains("fruits") {
                        self.mostRatedProductList.append(item)
                    }
                }
                self.updateData(on: self.mostRatedProductList)
            case .failure(let error):
                presentPRAlert(title: "Something went wrong!", message: error.rawValue, showOk: true)
            }
        }
    }
    
    func updateData(on products: [ProductList]) {
        self.productListArray = products
        DispatchQueue.main.async {
            self.stackView.arrangedSubviews.forEach {
                self.stackView.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }
            for (index, item) in self.productListArray.enumerated() {
                let card = self.createCard(imageString: item.thumbnail, title: item.title, price: item.price, index: index)
                self.stackView.addArrangedSubview(card)
            }
        }
    }
    
    @objc private func profileButtonTapped() {
        let profile = ProfileVC()
        navigationController?.pushViewController(profile, animated: true)
    }
    
    @objc private func productImageTapped(_ gesture: UITapGestureRecognizer) {
        guard let imageView = gesture.view as? UIImageView
        else { return }
        let index = imageView.tag
        let product = productListArray[index]
        let detailsVC = ProductDetailsVC(productList: product)
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}
