//
//  UIViewController+Ext.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 23/12/25.
//

import UIKit

extension UIViewController {
    
    func presentPRAlert(title: String, message: String, showOk: Bool = false, showCancel: Bool = false, showLogout: Bool = false, onOk: (() -> Void)? = nil, onCancel: (() -> Void)? = nil, onLogout: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            if showOk {
                let okAction = UIAlertAction(title: "OK", style: .cancel) { _ in
                    onOk?()
                }
                alert.addAction(okAction)
            }
            if showCancel {
                let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { _ in
                    onCancel?()
                }
                alert.addAction(cancelAction)
            }
            if showLogout {
                let logoutAction = UIAlertAction(title: "Logout", style: .destructive) { _ in
                    onLogout?()
                }
                alert.addAction(logoutAction)
            }
            self.present(alert, animated: true)
        }
    }
}
