//
//  LatestRatesViewModel.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//
// ViewModels/LatestRatesViewModel.swift
import Foundation

enum FilterOption {
    case none
    case alphabetical
    case highestRate
    case lowestRate
}

final class LatestRatesViewModel {
    private(set) var forex: ForexModel?
    private(set) var filteredRates: [CurrencyRate] = []

    private var allRates: [CurrencyRate] = []
    private var search = ""
    private var filter: FilterOption = .none

    /// The currencies the Central Bank lists first. Everything else follows by code.
    private static let majors = ["USD", "EUR", "SGD", "GBP", "CHF", "JPY"]

    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?
    

    // Fetch data from network
    func fetchLatest() {
        APIClient.shared.fetchLatest { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let model):
                    self.forex = model
                    self.allRates = Self.rates(from: model.rates)
                    // Keeps any search or sort chosen while the rates were loading.
                    self.applyFilter(search: self.search, filter: self.filter)
                case .failure(let error):
                    self.onError?(Self.errorMessage(for: error))
                }
            }
        }
    }

    private static func rates(from dict: [String: String]) -> [CurrencyRate] {
        dict.compactMap { code, value in
            guard let quoted = Double(value.replacingOccurrences(of: ",", with: "")), quoted > 0 else {
                return nil
            }
            return CurrencyRate(code: code, quoted: quoted)
        }
    }

    // Filtering / sorting
    func applyFilter(search: String, filter: FilterOption) {
        self.search = search
        self.filter = filter

        var results = allRates

        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            results = results.filter {
                $0.code.localizedCaseInsensitiveContains(query)
                    || $0.name.localizedCaseInsensitiveContains(query)
            }
        }

        switch filter {
        case .none:
            results.sort { Self.majorsFirst($0.code, $1.code) }
        case .alphabetical:
            results.sort { $0.code < $1.code }
        case .highestRate:
            results.sort { $0.kyat > $1.kyat }
        case .lowestRate:
            results.sort { $0.kyat < $1.kyat }
        }

        filteredRates = results
        onUpdate?()
    }

    private static func majorsFirst(_ lhs: String, _ rhs: String) -> Bool {
        let left = majors.firstIndex(of: lhs) ?? majors.count
        let right = majors.firstIndex(of: rhs) ?? majors.count
        return left == right ? lhs < rhs : left < right
    }
    
    private static func errorMessage(for error: NetworkError) -> String {
        switch error {
        case .decodingError, .invalidResponse:
            return "The Central Bank of Myanmar sent rates this app can’t read. Try again later."
        case .serverError:
            return "The Central Bank of Myanmar’s server isn’t responding. Try again in a few minutes."
        case .unknown:
            return "Check your internet connection, then try again."
        }
    }
    
    
}
