//
//  Theme.swift
//  m-rate-ios
//

import UIKit

extension UIColor {
    /// The app's only colour besides black, white and grey. Marks the open currency.
    static let brand = UIColor(red: 0x14 / 255, green: 0x4F / 255, blue: 0x3D / 255, alpha: 1)

    /// Supporting text. Darker than the system's secondary label, to stay above 4.5:1.
    static let supportingText = UIColor.label.withAlphaComponent(0.62)
}

extension UIFont {
    /// Fixed-width digits, so decimal points line up down the list.
    static func digits(size: CGFloat, weight: Weight, textStyle: TextStyle) -> UIFont {
        UIFontMetrics(forTextStyle: textStyle)
            .scaledFont(for: .monospacedDigitSystemFont(ofSize: size, weight: weight))
    }

    static func scaled(size: CGFloat, weight: Weight, textStyle: TextStyle) -> UIFont {
        UIFontMetrics(forTextStyle: textStyle).scaledFont(for: .systemFont(ofSize: size, weight: weight))
    }
}
