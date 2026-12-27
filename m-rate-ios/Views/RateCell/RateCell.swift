//
//  RateCell.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//

import UIKit

final class RateCell: UITableViewCell {
    static let reuseId = "RateCell"

    static var closedHeight: CGFloat { UIFontMetrics(forTextStyle: .body).scaledValue(for: 64) }
    static var openHeight: CGFloat { UIFontMetrics(forTextStyle: .body).scaledValue(for: 208) }

    // Always visible
    private let codeLabel = UILabel()
    private let nameLabel = UILabel()
    private let rateLabel = UILabel()
    private let separator = UIView()

    // Visible when open
    private let panel = UIView()
    private let amountLabel = UILabel()
    private let unitLabel = UILabel()
    private let reverseLabel = UILabel()

    private var summaryTop: NSLayoutConstraint!
    private var summaryHeight: NSLayoutConstraint!

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupConstraints()
    }

    // MARK: - Configuration

    func configure(with rate: CurrencyRate, isOpen: Bool, showsSeparator: Bool) {
        codeLabel.text = rate.code
        nameLabel.text = rate.name
        rateLabel.text = rate.formattedKyat
        amountLabel.text = rate.formattedKyat
        unitLabel.text = "kyat for 1 \(rate.name)"
        reverseLabel.text = "10,000 kyat = \(rate.formattedPerTenThousandKyat) \(rate.code)"
        accessibilityLabel = "\(rate.name), \(rate.formattedKyat) kyat"

        summaryHeight.constant = Self.closedHeight
        setOpen(isOpen, showsSeparator: showsSeparator)
    }

    func setOpen(_ isOpen: Bool, showsSeparator: Bool) {
        summaryTop.constant = isOpen ? 8 : 0
        panel.alpha = isOpen ? 1 : 0
        rateLabel.alpha = isOpen ? 0 : 1
        separator.alpha = showsSeparator ? 1 : 0
        codeLabel.textColor = isOpen ? .onBrand : .label
        nameLabel.textColor = isOpen ? .onBrandSecondary : .supportingText

        accessibilityTraits = isOpen ? [.button, .selected] : .button
        contentView.accessibilityElements = isOpen
            ? [codeLabel, nameLabel, amountLabel, unitLabel, reverseLabel]
            : [codeLabel, nameLabel, rateLabel]
    }

    // MARK: - Setup

    private func setupViews() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.clipsToBounds = true

        panel.backgroundColor = .brand
        panel.layer.cornerRadius = 14
        panel.layer.cornerCurve = .continuous
        separator.backgroundColor = .separator

        codeLabel.font = .scaled(size: 17, weight: .semibold, textStyle: .body)
        nameLabel.font = .preferredFont(forTextStyle: .subheadline)
        rateLabel.font = .scaledDigits(size: 17, weight: .medium, textStyle: .body)
        rateLabel.textAlignment = .right

        amountLabel.font = .scaledDigits(size: 44, weight: .semibold, textStyle: .body)
        amountLabel.textColor = .onBrand
        amountLabel.adjustsFontSizeToFitWidth = true
        amountLabel.minimumScaleFactor = 0.5

        unitLabel.font = .preferredFont(forTextStyle: .subheadline)
        unitLabel.textColor = .onBrandSecondary
        unitLabel.adjustsFontSizeToFitWidth = true
        unitLabel.minimumScaleFactor = 0.7

        reverseLabel.font = .scaledDigits(size: 15, weight: .regular, textStyle: .subheadline)
        reverseLabel.textColor = .onBrandSecondary

        [codeLabel, nameLabel, rateLabel, amountLabel, unitLabel, reverseLabel].forEach {
            $0.adjustsFontForContentSizeCategory = true
        }

        // Truncate the name before the rate
        nameLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        rateLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        rateLabel.setContentHuggingPriority(.required, for: .horizontal)
    }

    private func setupConstraints() {
        let names = UIStackView(arrangedSubviews: [codeLabel, nameLabel])
        names.axis = .vertical
        names.spacing = 1

        let summary = UIStackView(arrangedSubviews: [names, rateLabel])
        summary.alignment = .center
        summary.spacing = 12

        [panel, summary, separator].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        [amountLabel, unitLabel, reverseLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            panel.addSubview($0)
        }

        summaryTop = summary.topAnchor.constraint(equalTo: contentView.topAnchor)
        summaryHeight = summary.heightAnchor.constraint(equalToConstant: Self.closedHeight)

        // Can't be required, the row is shorter than the panel's content while it animates
        let panelBottom = panel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        panelBottom.priority = .defaultHigh

        NSLayoutConstraint.activate([
            summaryTop,
            summaryHeight,
            summary.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            summary.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            panel.topAnchor.constraint(equalTo: contentView.topAnchor),
            panel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            panel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            panelBottom,

            amountLabel.topAnchor.constraint(equalTo: summary.bottomAnchor, constant: 4),
            amountLabel.leadingAnchor.constraint(equalTo: summary.leadingAnchor),
            amountLabel.trailingAnchor.constraint(equalTo: summary.trailingAnchor),

            unitLabel.topAnchor.constraint(equalTo: amountLabel.bottomAnchor),
            unitLabel.leadingAnchor.constraint(equalTo: summary.leadingAnchor),
            unitLabel.trailingAnchor.constraint(equalTo: summary.trailingAnchor),

            reverseLabel.topAnchor.constraint(equalTo: unitLabel.bottomAnchor, constant: 14),
            reverseLabel.leadingAnchor.constraint(equalTo: summary.leadingAnchor),
            reverseLabel.trailingAnchor.constraint(equalTo: summary.trailingAnchor),

            separator.leadingAnchor.constraint(equalTo: summary.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }
}
