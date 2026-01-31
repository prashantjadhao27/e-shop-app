//
//  UserList.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 01/01/26.
//

import Foundation

nonisolated
struct LoggedInUser: Codable {
    let firstName: String
    let lastName: String
    let username: String
    let image: String
}
