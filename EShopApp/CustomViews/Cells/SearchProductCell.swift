//
//  SearchProductCell.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 27/12/25.
//

import UIKit

class SearchProductCell: UITableViewCell {
    
    static let reuseID = "SearchProductCell"
    let productImageView = PRProductImageView(frame: .zero)
    let productBrandLabel = PRBrandLabel(fontSize: 16)
    let productTitleLabel = PRSecondaryTitleLabel(textAlignment: .left, fontSize: 15)
    let productPriceLabel = PRPriceLabel(fontSize: 16)
    
    private lazy var myCardView: UIView = {
        let cardView = UIView()
        cardView.backgroundColor = .secondarySystemGroupedBackground
        cardView.layer.cornerRadius = 15
        cardView.layer.shadowColor = UIColor.red.cgColor
        cardView.layer.shadowOpacity = 0.4
        cardView.layer.shadowOffset = CGSize(width: 3, height: 3)
        cardView.layer.shadowRadius = 8
        cardView.translatesAutoresizingMaskIntoConstraints = false
        return cardView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func set(productDetails: ProductList) {
        NetworkManager.shared.downloadImage(from: productDetails.thumbnail ) { [weak self] image in
            guard let self else { return }
            DispatchQueue.main.async { self.productImageView.image = image }
        }
        productBrandLabel.text = productDetails.brand ?? ""
        productTitleLabel.text = productDetails.title
        productPriceLabel.text = "$\(productDetails.price)"
    }

    private func configureUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.addSubview(myCardView)
        myCardView.addSubview(productImageView)
        myCardView.addSubview(productBrandLabel)
        myCardView.addSubview(productTitleLabel)
        myCardView.addSubview(productPriceLabel)
        
        NSLayoutConstraint.activate([
            myCardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            myCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 15),
            myCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            myCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            
            productImageView.leadingAnchor.constraint(equalTo: myCardView.leadingAnchor, constant: 10),
            productImageView.centerYAnchor.constraint(equalTo: myCardView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 110),
            productImageView.heightAnchor.constraint(equalToConstant: 110),
            
            productBrandLabel.topAnchor.constraint(equalTo: productImageView.topAnchor, constant: 5),
            productBrandLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 10),
            productBrandLabel.trailingAnchor.constraint(equalTo: myCardView.trailingAnchor, constant: -10),
            productBrandLabel.heightAnchor.constraint(equalToConstant: 18),
            
            productTitleLabel.topAnchor.constraint(equalTo: productBrandLabel.bottomAnchor, constant: 5),
            productTitleLabel.leadingAnchor.constraint(equalTo: productBrandLabel.leadingAnchor),
            productTitleLabel.trailingAnchor.constraint(equalTo: myCardView.trailingAnchor, constant: -10),
            
            productPriceLabel.topAnchor.constraint(equalTo: productTitleLabel.bottomAnchor, constant: 5),
            productPriceLabel.leadingAnchor.constraint(equalTo: productTitleLabel.leadingAnchor),
            productPriceLabel.trailingAnchor.constraint(equalTo: myCardView.trailingAnchor, constant: -10),
            productPriceLabel.heightAnchor.constraint(equalToConstant: 18),
        ])
    }
}
