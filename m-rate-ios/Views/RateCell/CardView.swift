//
//  CardView.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//
import UIKit

@IBDesignable
class CardView: UIView {

    @IBInspectable var cornerRadius: CGFloat = 12 {
        didSet { layer.cornerRadius = cornerRadius }
    }

    @IBInspectable var shadowColor: UIColor = .black {
        didSet { layer.shadowColor = shadowColor.cgColor }
    }

    @IBInspectable var shadowOpacity: Float = 0.2 {
        didSet { layer.shadowOpacity = shadowOpacity }
    }

    @IBInspectable var shadowOffset: CGSize = CGSize(width: 0, height: 4) {
        didSet { layer.shadowOffset = shadowOffset }
    }

    @IBInspectable var shadowRadius: CGFloat = 5 {
        didSet { layer.shadowRadius = shadowRadius }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundColor = .systemBackground // or your custom color
        layer.cornerRadius = cornerRadius
        layer.shadowColor = shadowColor.cgColor
        layer.shadowOpacity = shadowOpacity
        layer.shadowOffset = shadowOffset
        layer.shadowRadius = shadowRadius
        layer.masksToBounds = false
    }
}
