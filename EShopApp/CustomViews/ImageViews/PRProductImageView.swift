//
//  PRProductImageView.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 25/12/25.
//

import UIKit

class PRProductImageView: UIImageView {

    let placeholderImage = Images.placeholder
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configure() {
        backgroundColor = UIColor(red: 0.77, green: 0.69, blue: 0.83, alpha: 1.0)
        layer.cornerRadius = 8
        clipsToBounds = true
        image = placeholderImage
        translatesAutoresizingMaskIntoConstraints = false
    }
}
