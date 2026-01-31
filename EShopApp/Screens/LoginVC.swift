//
//  LoginVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 01/01/26.
//

import UIKit

class LoginVC: UIViewController, UITextFieldDelegate {
    
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let usernameTextField = UITextField()
    private let passwordTextField = UITextField()
    private let forgotPasswordButton = UIButton(type: .system)
    private let loginButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Login"
        setupUI()
        createKeyboardDismissGesture()
    }
    
    func createKeyboardDismissGesture() {
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        view.addGestureRecognizer(tap)
    }
    
    private func setupUI() {
        titleLabel.text = "Welcome Back"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        subtitleLabel.text = "Please log in to continue to EShop"
        subtitleLabel.font = .systemFont(ofSize: 15)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        usernameTextField.placeholder = "Enter Username"
        usernameTextField.delegate = self
        usernameTextField.returnKeyType = .next
        styleTextField(usernameTextField)
        passwordTextField.placeholder = "Enter Password"
        passwordTextField.isSecureTextEntry = true
        passwordTextField.delegate = self
        passwordTextField.returnKeyType = .next
        styleTextField(passwordTextField)
        forgotPasswordButton.setTitle("Forgot password?", for: .normal)
        forgotPasswordButton.titleLabel?.font = .systemFont(ofSize: 14)
        forgotPasswordButton.contentHorizontalAlignment = .right
        loginButton.setTitle("Sign in  →", for: .normal)
        loginButton.backgroundColor = .systemPurple
        loginButton.tintColor = .white
        loginButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        loginButton.layer.cornerRadius = 12
        loginButton.heightAnchor.constraint(equalToConstant: 52).isActive = true
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        activityIndicator.hidesWhenStopped = true
        let fieldStack = UIStackView(arrangedSubviews: [usernameTextField, passwordTextField])
        fieldStack.axis = .vertical
        fieldStack.spacing = 16
        let mainStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, fieldStack, forgotPasswordButton, loginButton, activityIndicator])
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }
    
    private func styleTextField(_ textField: UITextField) {
        textField.borderStyle = .none
        textField.layer.cornerRadius = 12
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.gray.cgColor
        textField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            textField.resignFirstResponder()
            loginTapped()
        }
        return true
    }
    
    private func login(username: String, password: String) {
        activityIndicator.startAnimating()
        NetworkManager.shared.getuserAthenticate(username: username, password: password) { [weak self] result in
            guard let self else { return }
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                switch result {
                case .success:
                    self.navigateToHome()
                case .failure(let error):
                    self.showAlert(error.rawValue)
                }
            }
        }
    }
    
    private func showAlert(_ message: String) {
        presentPRAlert(title: "Login Failed", message: message, showOk: true)
    }
    
    @objc private func loginTapped() {
        guard let username = usernameTextField.text, !username.isEmpty, let password = passwordTextField.text, !password.isEmpty else {
            showAlert("Please enter username and password")
            return
        }
        login(username: username, password: password)
    }
    
    private func navigateToHome() {
        let tabBarVC = PRTabBarController()

        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.window?.rootViewController = tabBarVC
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}
