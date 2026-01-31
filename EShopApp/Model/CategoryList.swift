//
//  CategoryList.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 23/12/25.
//

import Foundation

nonisolated
struct CategoryList: Codable, Hashable {
    let slug: String
    let name: String
    let url: String
//    let itemCount: Int
}
