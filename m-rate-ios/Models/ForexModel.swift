//
//  ForexModel.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//

struct ForexModel: Decodable {
    let timestamp: String
    let rates: [String: String]
}
