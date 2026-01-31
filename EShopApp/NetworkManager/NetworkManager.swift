//
//  NetworkManager.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 23/12/25.
//

import UIKit

class NetworkManager {
    
    static let shared = NetworkManager()
    private let baseURL: String = "https://dummyjson.com/products/categories"
    let cache = NSCache<NSString, UIImage>()
    typealias ResultCategoryListCompletion = Result<[CategoryList], PRError>
    typealias ResultProductListCompletion = Result<[ProductList], PRError>
    
    private init() {}
    
    func getCategoryList(completion: @escaping (ResultCategoryListCompletion) -> Void) {
        let endURL = "https://dummyjson.com/products/categories"
        guard let url = URL(string: endURL) else {
            completion(.failure(.invalidUrl))
            return
        }
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let _ = error {
                completion(.failure(.unableToComplete))
                return
            }
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                completion(.failure(.invalidResponse))
                return
            }
            guard let data else {
                completion(.failure(.invalidData))
                return
            }
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let category = try decoder.decode([CategoryList].self, from: data)
                completion(.success(category))
            } catch {
                completion(.failure(.invalidData))
            }
        }
        task.resume()
    }
    
    func getProductList(from urlString: String, completion: @escaping (ResultProductListCompletion) -> Void) {
        let endURL = urlString
        guard let url = URL(string: endURL) else {
            completion(.failure(.invalidUrl))
            return
        }
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let _ = error {
                completion(.failure(.unableToComplete))
                return
            }
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                completion(.failure(.invalidResponse))
                return
            }
            guard let data else {
                completion(.failure(.invalidData))
                return
            }
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let response = try decoder.decode(ProductResponse.self, from: data)
                completion(.success(response.products))
            } catch {
                completion(.failure(.invalidData))
            }
        }
        task.resume()
    }
    
    func getAllProductsList(completion: @escaping (ResultProductListCompletion) -> Void) {
        let endURL = "https://dummyjson.com/products"
        guard let url = URL(string: endURL) else {
            completion(.failure(.invalidUrl))
            return
        }
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let _ = error {
                completion(.failure(.unableToComplete))
                return
            }
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                completion(.failure(.invalidResponse))
                return
            }
            guard let data else {
                completion(.failure(.invalidData))
                return
            }
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let response = try decoder.decode(ProductResponse.self, from: data)
                completion(.success(response.products))
            } catch {
                completion(.failure(.invalidData))
            }
        }
        task.resume()
    }

    func downloadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        let cacheKey = NSString(string: urlString)
        if let image = cache.object(forKey: cacheKey) {
            completion(image)
            return
        }
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self, error == nil, let data, let response = response as? HTTPURLResponse, response.statusCode == 200, let image = UIImage(data: data) else {
                completion(nil)
                return
            }
            self.cache.setObject(image, forKey: cacheKey)
            completion(image)
        }
        task.resume()
    }
    
    func getuserAthenticate(username: String, password: String, completion: @escaping (Result<Void, PRError>) -> Void) {
        let endURL = "https://dummyjson.com/auth/login"
        guard let url = URL(string: endURL) else {
            completion(.failure(.invalidUrl))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "username": username,
            "password": password
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if error != nil {
                completion(.failure(.unableToComplete))
                return
            }
            guard
                let response = response as? HTTPURLResponse,
                response.statusCode == 200,
                let data
            else {
                completion(.failure(.invalidResponse))
                return
            }
            do {
                let user = try JSONDecoder().decode(LoggedInUser.self, from: data)
                let encoded = try JSONEncoder().encode(user)
                UserDefaults.standard.set(encoded, forKey: "loggedInUser")
                UserDefaults.standard.set(true, forKey: "isLoggedIn")
                completion(.success(()))
            } catch {
                completion(.failure(.invalidResponse))
            }
        }.resume()
    }
}
