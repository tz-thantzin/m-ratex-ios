//
//  LatestRatesViewModel.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//

import Foundation

enum FilterOption {
    case major
    case alphabetical
    case highestRate
    case lowestRate
}

final class LatestRatesViewModel {

    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?

    private(set) var filteredRates: [CurrencyRate] = []
    private(set) var ratesDate: String?
    private(set) var search = ""

    private var filter: FilterOption = .major
    private var allRates: [CurrencyRate] = []

    private static let majors = ["USD", "EUR", "SGD", "GBP", "CHF", "JPY"]

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.timeZone = TimeZone(identifier: "Asia/Yangon")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    // MARK: - Loading

    func fetchLatest() {
        APIClient.shared.fetchLatest { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let forex):
                self.update(with: forex)
            case .failure(let error):
                self.onError?(self.message(for: error))
            }
        }
    }

    private func update(with forex: ForexModel) {
        let rates = forex.rates.compactMap { code, value in
            parseRate(value).map { CurrencyRate(code: code, quoted: $0) }
        }
        guard !rates.isEmpty else {
            onError?(message(for: .decodingError))
            return
        }
        allRates = rates
        ratesDate = formatTimestamp(forex.timestamp)
        // User may have typed or sorted while we were loading
        applyFilter(search: search, filter: filter)
    }

    // MARK: - Filtering

    func applyFilter(search: String, filter: FilterOption) {
        self.search = search
        self.filter = filter
        filteredRates = sort(matching(search), by: filter)
        onUpdate?()
    }

    private func matching(_ search: String) -> [CurrencyRate] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return allRates }
        return allRates.filter {
            $0.code.localizedCaseInsensitiveContains(query) || $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    private func sort(_ rates: [CurrencyRate], by filter: FilterOption) -> [CurrencyRate] {
        switch filter {
        case .major:
            return rates.sorted { (majorRank($0), $0.code) < (majorRank($1), $1.code) }
        case .alphabetical:
            return rates.sorted { $0.code < $1.code }
        case .highestRate:
            return rates.sorted { $0.kyat > $1.kyat }
        case .lowestRate:
            return rates.sorted { $0.kyat < $1.kyat }
        }
    }

    private func majorRank(_ rate: CurrencyRate) -> Int {
        Self.majors.firstIndex(of: rate.code) ?? Self.majors.count
    }

    // MARK: - Helpers

    // API sends numbers as strings, e.g. "1,296.94"
    private func parseRate(_ value: String) -> Double? {
        guard let rate = Double(value.replacingOccurrences(of: ",", with: "")), rate > 0 else { return nil }
        return rate
    }

    private func formatTimestamp(_ timestamp: String) -> String {
        guard let seconds = TimeInterval(timestamp) else { return timestamp }
        return Self.dateFormatter.string(from: Date(timeIntervalSince1970: seconds))
    }

    private func message(for error: NetworkError) -> String {
        switch error {
        case .decodingError:
            return "The Central Bank of Myanmar sent rates this app can’t read. Try again later."
        case .serverError:
            return "The Central Bank of Myanmar’s server isn’t responding. Try again in a few minutes."
        case .unknown:
            return "Check your internet connection, then try again."
        }
    }
}
