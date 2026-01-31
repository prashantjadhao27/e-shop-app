//
//  PersistenceManager.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 28/12/25.
//

import Foundation

enum PersistenceActionType {
    case add, remove
}

enum PersistenceManager {
    
    static private let defaults = UserDefaults.standard
    typealias ResultProductList = Result<[ProductList], PRError>
    
    enum Keys {
        static let cartKey = "cart_items"
    }
    
    static func updateWith(product: ProductList, actionType: PersistenceActionType, completion: @escaping (PRError?) -> Void) {
        retrieveCartItems { result in
            switch result {
            case .success(var favorites):
                switch actionType {
                case .add:
                    guard !favorites.contains(product) else {
                        completion(.alreadyInCart)
                        return
                    }
                    favorites.append(product)
                case .remove:
                    favorites.removeAll { $0.id == product.id }
                }
                completion(save(favorites: favorites))
            case .failure(let error):
                completion(error)
            }
        }
    }
    
    static func retrieveCartItems(completion: @escaping (ResultProductList) -> Void) {
        guard let favoritesData = defaults.object(forKey: Keys.cartKey) as? Data else {
            completion(.success([]))
            return
        }
        do {
            let
            decoder = JSONDecoder()
            let favorites = try decoder.decode([ProductList].self, from: favoritesData)
            completion(. success(favorites))
        } catch {
            completion(.failure(.unableToSaveCart))
        }
    }
    
    static func save(favorites: [ProductList]) -> PRError? {
        do {
            let encoder = JSONEncoder ()
            let encodedFavorites = try encoder.encode(favorites)
            defaults.set(encodedFavorites, forKey: Keys.cartKey)
            return nil
        } catch {
            return .unableToSaveCart
        }
    }
}
