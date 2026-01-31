//
//  UIHelper.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 22/12/25.
//

import UIKit

enum UIHelper {
    
    static func createTwoColumnFlowLayout(in view: UIView) -> UICollectionViewFlowLayout {
        let width = view.bounds.width
        let padding: CGFloat = 12
        let minimumItemSpacing: CGFloat = 10
        let totalPadding = padding * 2
        let availableWidth = width - totalPadding - minimumItemSpacing
        let itemWidth = availableWidth / 2
        let flowLayout = UICollectionViewFlowLayout()
        flowLayout.sectionInset = UIEdgeInsets(top: padding, left: padding, bottom: padding, right: padding)
        flowLayout.itemSize = CGSize(width: itemWidth, height: itemWidth + 45)
        return flowLayout
    }
}
