//
//  ForexModel.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/11.
//
// Models/ForexModel.swift

struct ForexModel: Codable {
    let timestamp: String 
    let rates: [String: String]

    enum CodingKeys: String, CodingKey {
        case timestamp
        case rates
    }
}

