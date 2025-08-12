//
//  APIClient.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//

import Foundation
import Alamofire

enum NetworkError: Error, Equatable {
    case invalidResponse
    case decodingError
    case serverError
    case unknown(Error)

    static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidResponse, .invalidResponse),
             (.decodingError, .decodingError),
             (.serverError, .serverError):
            return true
        case (.unknown, .unknown):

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

    func fetchLatest(completion: @escaping (Result<ForexModel, NetworkError>) -> Void) {
        let url = "\(baseURL)/latest"
        AF.request(url, method: .get).validate().responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    let decoder = JSONDecoder()
                    let forex = try decoder.decode(ForexModel.self, from: data)
                    completion(.success(forex))
                } catch {
                    completion(.failure(.decodingError))
                }
            case .failure(let error):
                if let statusCode = response.response?.statusCode, statusCode != 200 {
                    completion(.failure(.serverError))
                } else {
                    completion(.failure(.unknown(error)))
                }
            }
        }
    }
}

