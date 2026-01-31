//
//  CategoryCell.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

class CategoryCell: UICollectionViewCell {
    
    static let reuseID = "CategoryCell"
    let avatarImageView = PRProductImageView(frame: .zero)
    let categoryNameLabel = PRTitleLabel(textAlignment: .center, fontSize: 19)
    let productCountLabel = PRSecondaryTitleLabel(textAlignment: .center, fontSize: 16)

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func set(category: CategoryList) {
        avatarImageView.image = UIImage(named: category.slug)
        categoryNameLabel.text = category.name
        productCountLabel.text = "15 items" // "\(category.count) items"
    }
    
    func configureUI() {
        contentView.layer.shadowColor = UIColor.cyan.cgColor
        contentView.layer.shadowOpacity = 0.5
        contentView.layer.shadowOffset = CGSize(width: 5, height: 5)
        contentView.layer.shadowRadius = 8
        contentView.addSubview(avatarImageView)
        contentView.addSubview(categoryNameLabel)
        contentView.addSubview(productCountLabel)
        
        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            avatarImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            avatarImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            categoryNameLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor, constant: 175),
            categoryNameLabel.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            categoryNameLabel.widthAnchor.constraint(equalToConstant: 130),
            categoryNameLabel.heightAnchor.constraint(equalToConstant: 25),
            
            productCountLabel.topAnchor.constraint(equalTo: categoryNameLabel.topAnchor, constant: 20),
            productCountLabel.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            productCountLabel.widthAnchor.constraint(equalToConstant: 130),
            productCountLabel.heightAnchor.constraint(equalToConstant: 25),
        ])
    }
}
