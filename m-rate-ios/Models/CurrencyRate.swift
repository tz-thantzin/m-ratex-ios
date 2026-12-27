//
//  CurrencyRate.swift
//  m-rate-ios
//

import Foundation

struct CurrencyRate {
    let code: String
    let name: String
    let kyat: Double

    // CBM quotes these per 100 units
    private static let quotedPerHundred: Set<String> = ["JPY", "KHR", "IDR", "KRW", "LAK", "VND"]
    private static let locale = Locale(identifier: "en_US")

    init(code: String, quoted: Double) {
        self.code = code
        self.name = Self.locale.localizedString(forCurrencyCode: code) ?? code
        self.kyat = Self.quotedPerHundred.contains(code) ? quoted / 100 : quoted
    }

    var formattedKyat: String { Self.format(kyat) }
    var formattedPerTenThousandKyat: String { Self.format(10_000 / kyat) }

    private static func format(_ value: Double) -> String {
        let digits = value < 1 ? 4 : 2
        return value.formatted(.number.precision(.fractionLength(digits)).locale(locale))
    }
}
