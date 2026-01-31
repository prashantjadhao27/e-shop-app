//
//  ProfileVC.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 01/01/26.
//

import UIKit

class ProfileVC: UIViewController {
    
    private let headerView = UIView()
    private let profileImageView = UIImageView()
    private let nameLabel = UILabel()
    private let usernameLabel = UILabel()
    
    init() {
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemMint
        configureHeaderView()
        configureProfileImage()
        configureLabels()
        layoutUI()
        loadUserData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        title = "Profile"
        let config = UIImage.SymbolConfiguration(weight: .heavy)
        let logoutImage = SFSymbols.logout?.applyingSymbolConfiguration(config)
        let logoutButton = UIBarButtonItem(image: logoutImage, style: .plain, target: self, action: #selector(logoutTapped))
        logoutButton.tintColor = .systemRed
        navigationItem.rightBarButtonItem = logoutButton
        navigationController?.navigationBar.backgroundColor = .quaternarySystemFill
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        addBottomCurveToHeader()
    }
    
    private func configureHeaderView() {
        headerView.backgroundColor = .purple.withAlphaComponent(0.5)
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
    }
    
    private func configureProfileImage() {
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.cornerRadius = 55
        profileImageView.layer.borderWidth = 4
        profileImageView.layer.borderColor = UIColor.white.cgColor
        profileImageView.clipsToBounds = true
        profileImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(profileImageView)
    }
    
    private func configureLabels() {
        nameLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        nameLabel.textAlignment = .center
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        usernameLabel.font = .systemFont(ofSize: 14, weight: .regular)
        usernameLabel.textColor = .secondaryLabel
        usernameLabel.textAlignment = .center
        usernameLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nameLabel)
        view.addSubview(usernameLabel)
    }
    
    private func layoutUI() {
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 220),
            
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -55),
            profileImageView.widthAnchor.constraint(equalToConstant: 110),
            profileImageView.heightAnchor.constraint(equalToConstant: 110),
            
            nameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            usernameLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            usernameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            usernameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        addBottomCurveToHeader()
    }
    
    private func addBottomCurveToHeader() {
        let path = UIBezierPath(roundedRect: headerView.bounds, byRoundingCorners: [.bottomLeft, .bottomRight], cornerRadii: CGSize(width: 40, height: 40))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        headerView.layer.mask = mask
    }
    
    private func loadUserData() {
        guard let data = UserDefaults.standard.data(forKey: "loggedInUser"),
            let user = try? JSONDecoder().decode(LoggedInUser.self, from: data)
        else { return }
        nameLabel.text = "\(user.firstName) \(user.lastName)"
        usernameLabel.text = "@\(user.username)"
//        if let url = URL(string: user.image) {
//            NetworkManager.shared.downloadImage(from: url.absoluteString) { [weak self] image in
//                DispatchQueue.main.async {
                    self.profileImageView.image = UIImage(imageLiteralResourceName: "ironman")
//                }
//            }
//        }
    }
    
    private func performLogout() {
        UserDefaults.standard.removeObject(forKey: "loggedInUser")
        let loginVC = LoginVC()
        let navController = UINavigationController(rootViewController: loginVC)
        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.window?.rootViewController = navController
            sceneDelegate.window?.makeKeyAndVisible()
        }
    }
    
    @objc private func logoutTapped() {
        presentPRAlert(title: "Logout!", message: "Are you sure you want to logout?", showCancel: true, showLogout: true, onLogout: {
            self.performLogout()
        })
    }
}
