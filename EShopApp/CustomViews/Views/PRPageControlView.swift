//
//  PRPageControlView.swift
//  EShopApp
//
//  Created by Prashant Ranjit Jadhao on 26/12/25.
//

import UIKit

class PRPageControlView: UIView, UIScrollViewDelegate {

    private let scrollView = UIScrollView()
    private let pageControl = UIPageControl()
    private var images: [UIImage] = []
    private let itemWidthRatio: CGFloat = 0.95
    private let itemSpacing: CGFloat = 15
    private var autoScrollTimer: Timer?
    private let autoScrollInterval: TimeInterval = 3

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupScrollAndPageControl()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.frame = bounds
        pageControl.frame = CGRect(x: 0, y: bounds.height - 25, width: bounds.width, height: 20)
    }
    
    private func setupScrollAndPageControl() {
        NotificationCenter.default.addObserver(self, selector: #selector(stopAutoScroll), name: UIApplication.willResignActiveNotification, object: nil)
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .systemGreen
        pageControl.pageIndicatorTintColor = .label
        scrollView.delegate = self
        scrollView.decelerationRate = .fast
        scrollView.clipsToBounds = false
        scrollView.isPagingEnabled = false
        scrollView.showsHorizontalScrollIndicator = false
        pageControl.addTarget(self, action: #selector(pageControlChanged), for: .valueChanged)
        addSubview(scrollView)
        addSubview(pageControl)
    }

    func configure(with imageUrls: [String]) {
        images.removeAll()
        scrollView.subviews.forEach { $0.removeFromSuperview() }
        pageControl.numberOfPages = imageUrls.count
        for urlString in imageUrls {
            let imageView = UIImageView()
            imageView.image = Images.placeholder
            imageView.contentMode = .scaleToFill
            imageView.layer.cornerRadius = 10
            imageView.clipsToBounds = true
            imageView.backgroundColor = UIColor(red: 0.77, green: 0.69, blue: 0.83, alpha: 1.0)
            self.scrollView.addSubview(imageView)
            NetworkManager.shared.downloadImage(from: urlString) { [weak self] image in
                guard let self, let image else { return }
                DispatchQueue.main.async {
                    imageView.image = image
                    self.updateImageFrames()
                }
            }
        }
    }

    private func updateImageFrames() {
        let imageViews = scrollView.subviews.compactMap { $0 as? UIImageView }
        let isSingleItem = imageViews.count == 1
        let itemWidth = isSingleItem ? bounds.width : bounds.width * itemWidthRatio
        let itemHeight = bounds.height
        let spacing = isSingleItem ? 0 : itemSpacing
        for (index, view) in imageViews.enumerated() {
            let x = CGFloat(index) * (itemWidth + spacing)
            view.frame = CGRect(x: x, y: 0, width: itemWidth, height: itemHeight)
        }
        let totalWidth = CGFloat(imageViews.count) * itemWidth + CGFloat(max(0, imageViews.count - 1)) * spacing
        scrollView.contentSize = CGSize(width: totalWidth, height: itemHeight)
        scrollView.isScrollEnabled = !isSingleItem
        pageControl.isHidden = isSingleItem
        startAutoScrollIfNeeded()
    }
    
    private func startAutoScrollIfNeeded() {
        stopAutoScroll()
        guard pageControl.numberOfPages > 1 else { return }
        autoScrollTimer = Timer.scheduledTimer(
            timeInterval: autoScrollInterval,
            target: self,
            selector: #selector(autoScrollToNext),
            userInfo: nil,
            repeats: true
        )
    }

    @objc private func stopAutoScroll() {
        autoScrollTimer?.invalidate()
        autoScrollTimer = nil
    }
    
    @objc private func autoScrollToNext() {
        let islastItem = pageControl.numberOfPages - 1 == pageControl.currentPage + 1
        let spacing = islastItem ? 7 : itemSpacing
        let itemWidth = bounds.width * itemWidthRatio
        let pageWidth = itemWidth + spacing
        let nextPage = (pageControl.currentPage + 1) % pageControl.numberOfPages
        pageControl.currentPage = nextPage
        let targetX = CGFloat(nextPage) * pageWidth
        scrollView.setContentOffset(CGPoint(x: targetX, y: 0), animated: true)
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        stopAutoScroll()
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        startAutoScrollIfNeeded()
    }
    
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard pageControl.numberOfPages > 1 else { return }
        let itemWidth = bounds.width * itemWidthRatio
        let pageWidth = itemWidth + itemSpacing
        let page = round(targetContentOffset.pointee.x / pageWidth)
        targetContentOffset.pointee.x = page * pageWidth
        pageControl.currentPage = Int(page)
    }

    @objc private func pageControlChanged(_ sender: UIPageControl) {
        let islastItem = pageControl.numberOfPages == pageControl.currentPage + 1
        let spacing = islastItem ? 7 : itemSpacing
        let itemWidth = bounds.width * itemWidthRatio
        let pageWidth = itemWidth + spacing
        let targetX = CGFloat(sender.currentPage) * pageWidth
        let targetOffset = CGPoint(x: targetX, y: 0)
        scrollView.setContentOffset(targetOffset, animated: true)
    }
}
