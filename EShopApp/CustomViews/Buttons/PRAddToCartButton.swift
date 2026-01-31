//
//  PRAddToCartButton.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 28/12/25.
//

import UIKit

class PRAddToCartButton: UIButton {
    
    private let defaultBtnTitle = "Add to Cart"
    private let goToCartBtnTitle = "Go to Cart"
    private(set) var isInGoToCartState = false

    init(title: String) {
        super.init(frame: .zero)
        configure(title: title)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func configure(title: String) {
        translatesAutoresizingMaskIntoConstraints = false
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = .systemPurple
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        config.titleAlignment = .leading
        config.imagePlacement = .trailing
        config.imagePadding = 6
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 20, bottom: 14, trailing: 20)
        var attributedTitle = AttributedString(title)
        attributedTitle.font = .systemFont(ofSize: 16, weight: .bold)
        config.attributedTitle = attributedTitle
        configuration = config
        contentHorizontalAlignment = .leading
    }
    
    func updateTitle(inCart: Bool) {
        guard inCart, !isInGoToCartState else { return }
        isInGoToCartState = true
        var config = configuration
        var attributedTitle = AttributedString(goToCartBtnTitle)
        attributedTitle.font = .systemFont(ofSize: 16, weight: .bold)
        config?.attributedTitle = attributedTitle
        config?.image = SFSymbols.arrowRight
        config?.baseBackgroundColor = .systemGreen
        config?.titleAlignment = .trailing
        UIView.animate(withDuration: 0.35,
                        delay: 0,
                        options: .curveEaseInOut) {
            self.configuration = config
            self.contentHorizontalAlignment = .trailing
            self.layoutIfNeeded()
        }
    }
    
    private func animateToGoToCart() {
        UIView.animate(withDuration: 0.15, animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.6
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.transform = .identity
                self.alpha = 1.0
            }
        }
    }
}
