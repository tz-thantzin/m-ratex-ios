//
//  CurrencyRate.swift
//  m-rate-ios
//

import Foundation

struct CurrencyRate {
    let code: String
    let name: String
    /// Kyat for a single unit of the currency.
    let kyat: Double

    /// The Central Bank quotes these per 100 units, so they are scaled down to one.
    private static let quotedPerHundred: Set<String> = ["JPY", "KHR", "IDR", "KRW", "LAK", "VND"]

    init(code: String, quoted: Double) {
        self.code = code
        self.name = Locale(identifier: "en_US").localizedString(forCurrencyCode: code) ?? code
        self.kyat = Self.quotedPerHundred.contains(code) ? quoted / 100 : quoted
    }

    var formattedKyat: String { Self.format(kyat) }

    /// What a 10,000 kyat note is worth in this currency.
    var formattedPerTenThousandKyat: String { Self.format(10_000 / kyat) }

    private static func format(_ value: Double) -> String {
        // Two decimals would round a dong or a kip down to almost nothing.
        let digits = value < 1 ? 4 : 2
        return value.formatted(
            .number.precision(.fractionLength(digits)).locale(Locale(identifier: "en_US"))
        )
    }
}
