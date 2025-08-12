//
//  LatestRatesViewModel.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//
// ViewModels/LatestRatesViewModel.swift
import Foundation
import UIKit

enum FilterOption {
    case none
    case alphabetical
    case highestRate
    case lowestRate
}

final class LatestRatesViewModel {
    private(set) var forex: ForexModel?
    private(set) var filteredRates: [(code: String, rate: Double)] = []

    private var allRates: [(code: String, rate: Double)] = []
    
    
    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?
    

    // Fetch data from network
    func fetchLatest() {
        APIClient.shared.fetchLatest { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let model):
                    self?.forex = model
                    self?.prepareRates(from: model.rates)
                    self?.filteredRates = self?.allRates ?? []
                    self?.onUpdate?()
                case .failure(let error):
                    self?.onError?(Self.errorMessage(for: error))
                }
            }
        }
    }

    private func prepareRates(from dict: [String: String]) {
        var arr: [(String, Double)] = []
        for (k, v) in dict {
            if let d = Double(v.replacingOccurrences(of: ",", with: "")) {
                arr.append((k, d))
            } else {
                // try to parse non numeric? we can skip or set 0
                arr.append((k, 0.0))
            }
        }
        allRates = arr
    }

    // Filtering / sorting
    func applyFilter(search: String, filter: FilterOption) {
        var results = allRates

        if !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let q = search.lowercased()
            results = results.filter { $0.0.lowercased().contains(q) }
        }

        switch filter {
        case .none:
            break
        case .alphabetical:
            results.sort { $0.0 < $1.0 }
        case .highestRate:
            results.sort { $0.rate > $1.rate }
        case .lowestRate:
            results.sort { $0.rate < $1.rate }
        }

        filteredRates = results
        onUpdate?()
    }
    
    private static func errorMessage(for error: NetworkError) -> String {
        switch error {
        case .decodingError: return "Data error"
        case .serverError: return "Server error"
        case .invalidResponse: return "Invalid response"
        case .unknown(let err): return err.localizedDescription
        }
    }
    
    
}
