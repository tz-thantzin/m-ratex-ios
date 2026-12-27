//
//  APIClient.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//

import Foundation
import Alamofire

enum NetworkError: Error {
    case decodingError
    case serverError
    case unknown(Error)

    init(_ error: AFError) {
        switch error {
        case .responseValidationFailed:
            self = .serverError
        case .responseSerializationFailed:
            self = .decodingError
        default:
            self = .unknown(error)
        }
    }
}

extension NetworkError: Equatable {
    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.decodingError, .decodingError),
             (.serverError, .serverError),
             (.unknown, .unknown):
            return true
        default:
            return false
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private init() {}

    private let baseURL = "https://forex.cbm.gov.mm/index.php/api"

    /// `completion` is called on the main queue.
    func fetchLatest(completion: @escaping (Result<ForexModel, NetworkError>) -> Void) {
        AF.request("\(baseURL)/latest")
            .validate()
            .responseDecodable(of: ForexModel.self) { response in
                completion(response.result.mapError(NetworkError.init))
            }
    }
}
