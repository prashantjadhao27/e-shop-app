//
//  PRError.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 23/12/25.
//

import Foundation

enum PRError: String, Error {
    case invalidUrl = "This url is invalid request failed. Please try again."
    case unableToComplete = "Unable to complete your request. Please try again."
    case invalidResponse = "Invalid response from the server. Please try again."
    case invalidData = "Data received from the server is invalid. Please try again."
    case unableToSaveCart = "There was an error while adding into cart Please try again."
    case alreadyInCart = "You've already added that into cart."
    case invalidCredentials = "Invalid credentials!. Please try again."
}
