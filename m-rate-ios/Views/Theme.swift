//
//  Theme.swift
//  m-rate-ios
//

import UIKit

extension UIColor {
    static let brand = UIColor(red: 0x14 / 255, green: 0x4F / 255, blue: 0x3D / 255, alpha: 1)
    static let onBrand = UIColor.white
    static let onBrandSecondary = UIColor.white.withAlphaComponent(0.8)

    // secondaryLabel doesn't reach 4.5:1 on white
    static let supportingText = UIColor.label.withAlphaComponent(0.62)
}

extension UIFont {
    static func scaled(size: CGFloat, weight: Weight, textStyle: TextStyle) -> UIFont {
        UIFontMetrics(forTextStyle: textStyle)
            .scaledFont(for: .systemFont(ofSize: size, weight: weight))
    }

    static func scaledDigits(size: CGFloat, weight: Weight, textStyle: TextStyle) -> UIFont {
        UIFontMetrics(forTextStyle: textStyle)
            .scaledFont(for: .monospacedDigitSystemFont(ofSize: size, weight: weight))
    }
}
