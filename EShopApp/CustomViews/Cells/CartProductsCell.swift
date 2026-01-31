//
//  CartProductsCell.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 28/12/25.
//

import UIKit

protocol CartProductsCellDelegate: AnyObject {
    func cartCell(_ cell: CartProductsCell, didUpdateQuantity qty: Int)
    func cartCellDidTapDelete(_ cell: CartProductsCell)
    func cartCellDidTapImage(_ cell: CartProductsCell)
}

class CartProductsCell: UITableViewCell {
    
    static let reuseID = "CartProductsCell"
    private var quantity: Int = 1
    private var unitPrice: Double = 0
    
    let productImageView = PRProductImageView(frame: .zero)
    let productTitleLabel = PRTitleLabel(textAlignment: .left, fontSize: 15)
    let productPriceLabel = PRPriceLabel(fontSize: 14)
    let quantityLabel = UILabel()
    let addButton = UIButton(type: .system)
    let minusButton = UIButton(type: .system)
    let deleteButton = UIButton(type: .system)
    
    weak var delegate: CartProductsCellDelegate?
    
    private lazy var myCardView: UIView = {
        let cardView = UIView()
        cardView.layer.cornerRadius = 15
        cardView.translatesAutoresizingMaskIntoConstraints = false
        return cardView
    }()
    
    private lazy var qtyControlStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [minusButton, quantityLabel, addButton])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.alignment = .center
        return stack
    }()
    
    private lazy var titleQtyStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [productTitleLabel, qtyControlStack])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureCell()
        layoutUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        quantity = 1
    }
    
    func set(productDetails: ProductList, qty: Int) {
        NetworkManager.shared.downloadImage(from: productDetails.thumbnail) { [weak self] image in
            guard let self else { return }
            DispatchQueue.main.async { self.productImageView.image = image }
        }
        productTitleLabel.text = productDetails.title
        unitPrice = Double(productDetails.price)
        quantity = qty
        updatePriceUI()
        updateQuantityUI()
    }
    
    private func updatePriceUI() {
        let total = unitPrice * Double(quantity)
        productPriceLabel.text = "$\(String(format: "%.2f", total))"
    }

    private func updateQuantityUI() {
        quantityLabel.text = "Qty: \(quantity)"
        minusButton.isEnabled = quantity > 1
        minusButton.alpha = quantity > 1 ? 1.0 : 0.4
    }
    
    private func configureCell() {
        selectionStyle = .none
        backgroundColor = .systemBackground
        productImageView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageTapped))
        productImageView.addGestureRecognizer(tapGesture)
        
        productTitleLabel.numberOfLines = 2
        productTitleLabel.lineBreakMode = .byWordWrapping
        
        quantityLabel.text = "Qty: 1"
        quantityLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        quantityLabel.textColor = .secondaryLabel
        
        configureStepperButton(addButton, title: "+")
        configureStepperButton(minusButton, title: "−")
        addButton.addTarget(self, action: #selector(increaseQty), for: .touchUpInside)
        minusButton.addTarget(self, action: #selector(decreaseQty), for: .touchUpInside)
        
        deleteButton.setImage(SFSymbols.cartDelete, for: .normal)
        deleteButton.tintColor = .systemRed
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
    }

    private func configureStepperButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        button.sizeToFit()
        button.setTitleColor(.label, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor.constraint(equalToConstant: 22).isActive = true
        button.heightAnchor.constraint(equalToConstant: 22).isActive = true
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.label.cgColor
        button.layer.cornerRadius = 10
    }
    
    private func layoutUI() {
        contentView.addSubview(myCardView)
        [productImageView, productPriceLabel, titleQtyStack, deleteButton].forEach {
            myCardView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            myCardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            myCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            myCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            myCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),

            productImageView.leadingAnchor.constraint(equalTo: myCardView.leadingAnchor, constant: 5),
            productImageView.topAnchor.constraint(equalTo: myCardView.topAnchor, constant: 5),
            productImageView.widthAnchor.constraint(equalToConstant: 90),
            productImageView.heightAnchor.constraint(equalToConstant: 90),

            productPriceLabel.topAnchor.constraint(equalTo: myCardView.topAnchor, constant: 10),
            productPriceLabel.trailingAnchor.constraint(equalTo: myCardView.trailingAnchor, constant: -10),

            titleQtyStack.topAnchor.constraint(equalTo: productImageView.topAnchor, constant: 5),
            titleQtyStack.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 10),
            titleQtyStack.trailingAnchor.constraint(equalTo: productPriceLabel.leadingAnchor, constant: -10),

            deleteButton.topAnchor.constraint(equalTo: productPriceLabel.bottomAnchor, constant: 25),
            deleteButton.trailingAnchor.constraint(equalTo: myCardView.trailingAnchor, constant: -10),
            deleteButton.widthAnchor.constraint(equalToConstant: 20),
            deleteButton.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    @objc private func increaseQty() {
        quantity += 1
        updateQuantityUI()
        updatePriceUI()
        delegate?.cartCell(self, didUpdateQuantity: quantity)
    }

    @objc private func decreaseQty() {
        guard quantity > 1 else { return }
        quantity -= 1
        updateQuantityUI()
        updatePriceUI()
        delegate?.cartCell(self, didUpdateQuantity: quantity)
    }
    
    @objc private func deleteButtonTapped() {
        delegate?.cartCellDidTapDelete(self)
    }
    
    @objc private func imageTapped() {
        delegate?.cartCellDidTapImage(self)
    }
}
