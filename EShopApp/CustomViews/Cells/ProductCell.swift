//
//  ProductCell.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 24/12/25.
//

import UIKit

class ProductCell: UICollectionViewCell {
    
    static let reuseID = "ProductCell"
    let productImageView = PRProductImageView(frame: .zero)
    let productBrandLabel = PRBrandLabel(fontSize: 13)
    let productTitleLabel = PRSecondaryTitleLabel(textAlignment: .left, fontSize: 15)
    let productPriceLabel = PRPriceLabel(fontSize: 16)

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func set(product: ProductList) {
        NetworkManager.shared.downloadImage(from: product.thumbnail) { [weak self] image in
            guard let self else { return }
            DispatchQueue.main.async { self.productImageView.image = image }
        }
        productBrandLabel.text = product.brand ?? "No Brands"
        productTitleLabel.text = product.title
        productPriceLabel.text = "$\(product.price)"
    }
    
    func configureUI() {
        contentView.layer.shadowColor = UIColor.label.cgColor
        contentView.layer.shadowOpacity = 0.3
        contentView.layer.shadowRadius = 4
        contentView.addSubview(productImageView)
        contentView.addSubview(productBrandLabel)
        contentView.addSubview(productTitleLabel)
        contentView.addSubview(productPriceLabel)
        
        NSLayoutConstraint.activate([
            productImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            productImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            productImageView.heightAnchor.constraint(equalToConstant: 165),
            
            productBrandLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor),
            productBrandLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor, constant: 5),
            productBrandLabel.widthAnchor.constraint(equalToConstant: 130),
            productBrandLabel.heightAnchor.constraint(equalToConstant: 18),
            
            productTitleLabel.topAnchor.constraint(equalTo: productBrandLabel.bottomAnchor),
            productTitleLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor, constant: 5),
            productTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -5),
            productTitleLabel.heightAnchor.constraint(equalToConstant: 18),
            
            productPriceLabel.topAnchor.constraint(equalTo: productTitleLabel.bottomAnchor),
            productPriceLabel.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor, constant: 5),
            productPriceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -5),
            productPriceLabel.heightAnchor.constraint(equalToConstant: 18),
        ])
    }
}
