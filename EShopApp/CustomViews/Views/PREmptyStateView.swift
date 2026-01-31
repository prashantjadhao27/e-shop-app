//
//  PREmptyStateView.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 23/12/25.
//

import UIKit

class PREmptyStateView: UIView {
    
    let messageLabel = PRTitleLabel(textAlignment: .center, fontSize: 28)
    let logoImageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }
    
    required init?(coder: NSCoder) {
        fatalError ("init(coder:) has not been implemented")
    }
    
    convenience init(message: String) {
        self.init(frame: . zero)
        messageLabel.text = message
    }
    
    private func configure() {
        addSubview(messageLabel)
        messageLabel.numberOfLines = 3
        messageLabel.textColor = .secondaryLabel
        
        NSLayoutConstraint.activate([
            messageLabel.centerYAnchor.constraint(equalTo: self.centerYAnchor, constant: -150),
            messageLabel.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 40),
            messageLabel.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -40),
            messageLabel.heightAnchor.constraint(equalToConstant: 150),
        ])
    }
}
