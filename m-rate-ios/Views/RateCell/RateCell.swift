//
//  RateCell.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//

import UIKit


class RateCell: UITableViewCell {
    static let reuseId = "RateCell"
    
    @IBOutlet weak var codeLabel: UILabel!
    @IBOutlet weak var rateLabel: UILabel!
    
    // Set of currencies that need to be divided by 100
    private let divideBy100Currencies: Set<String> = [
        "JPY", "KHR", "IDR", "KRW", "LAK", "VND"
    ]
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func configure(code: String, rate: Double) {
        codeLabel.text = code
        rateLabel.text = formatRate(code: code, rate: rate)
    }
    
    private func formatRate(code: String, rate: Double) -> String {
        var displayRate = rate
        if divideBy100Currencies.contains(code) {
            displayRate = rate / 100
        }
        
        // mimic formatRate behaviour (customize as needed)
        if code == "JPY" {
            return String(format: "%.2f", displayRate)
        }
        return String(format: "%.2f", displayRate)
    }
}

