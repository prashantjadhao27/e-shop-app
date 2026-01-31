//
//  ProductList.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 24/12/25.
//

import Foundation

nonisolated
struct ProductList: Codable, Hashable {
    let id: Int
    let thumbnail: String
    let brand: String?
    let title: String
    let price: Double
    let rating: Double
    let tags: [String]
    let description: String
    let discountPercentage: Double
    let minimumOrderQuantity: Int
    let images: [String]
}

nonisolated
struct ProductResponse: Codable {
    let products: [ProductList]
}
