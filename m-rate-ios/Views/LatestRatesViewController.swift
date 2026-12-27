//
//  LatestRatesViewController.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//

import UIKit

final class LatestRatesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var titleStack: UIStackView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var ratesAsOfLabel: UILabel!
    @IBOutlet private weak var controlsStack: UIStackView!
    @IBOutlet private weak var filterSegment: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!

    // UISearchTextField loses its icon and background when loaded from a storyboard
    private let searchField = UISearchTextField()

    // MARK: - Properties

    private let viewModel = LatestRatesViewModel()
    private let filters: [(title: String, option: FilterOption)] = [
        ("Major", .major),
        ("A–Z", .alphabetical),
        ("Highest", .highestRate),
        ("Lowest", .lowestRate)
    ]
    private var openCode: String? = "USD"
    private var searchWorkItem: DispatchWorkItem?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupHeader()
        setupSearchField()
        setupFilterSegment()
        setupTableView()
        bindViewModel()
        loadRates()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // Not much height on a landscape phone, so make room for the list
        let isCompact = traitCollection.verticalSizeClass == .compact
        controlsStack.axis = isCompact ? .horizontal : .vertical
        titleStack.isHidden = isCompact && searchField.isEditing
    }

    // MARK: - Setup

    private func setupHeader() {
        view.maximumContentSizeCategory = .accessibilityLarge
        titleLabel.font = .scaled(size: 28, weight: .bold, textStyle: .title1)
        titleLabel.adjustsFontForContentSizeCategory = true
        ratesAsOfLabel.textColor = .supportingText
    }

    private func setupSearchField() {
        searchField.placeholder = "Search currency..."
        searchField.font = .preferredFont(forTextStyle: .body)
        searchField.adjustsFontForContentSizeCategory = true
        searchField.autocapitalizationType = .none
        searchField.autocorrectionType = .no
        searchField.returnKeyType = .search
        searchField.accessibilityLabel = searchField.placeholder
        searchField.accessibilityTraits.insert(.searchField)
        searchField.delegate = self
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)

        controlsStack.insertArrangedSubview(searchField, at: 0)
        searchField.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
    }

    private func setupFilterSegment() {
        filterSegment.removeAllSegments()
        for (index, filter) in filters.enumerated() {
            filterSegment.insertSegment(withTitle: filter.title, at: index, animated: false)
        }
        filterSegment.selectedSegmentIndex = 0
        filterSegment.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
    }

    private func setupTableView() {
        tableView.register(RateCell.self, forCellReuseIdentifier: RateCell.reuseId)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.contentInset.bottom = 16
        tableView.contentInsetAdjustmentBehavior = .always

        view.keyboardLayoutGuide.usesBottomSafeArea = false
        tableView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor).isActive = true

        // Row heights are scaled by hand, so they don't pick up a new text size on their own
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _) in
            self.tableView.reloadData()
        }
    }

    private func bindViewModel() {
        viewModel.onUpdate = { [weak self] in
            self?.showRates()
        }
        viewModel.onError = { [weak self] message in
            self?.showError(message)
        }
    }

    // MARK: - Actions

    @objc private func filterChanged() {
        applyFilter()
        if !viewModel.filteredRates.isEmpty {
            tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        }
    }

    @objc private func searchChanged() {
        searchWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.applyFilter()
        }
        searchWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }

    private func applyFilter() {
        let filter = filters[filterSegment.selectedSegmentIndex].option
        viewModel.applyFilter(search: searchField.text ?? "", filter: filter)
    }

    // MARK: - State

    private func loadRates() {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()
        tableView.backgroundView = indicator
        viewModel.fetchLatest()
    }

    private func showRates() {
        guard let date = viewModel.ratesDate else { return }
        ratesAsOfLabel.text = "Central Bank of Myanmar, \(date)"
        tableView.backgroundView = viewModel.filteredRates.isEmpty ? makeNoResultsView() : nil
        tableView.reloadData()
    }

    private func showError(_ message: String) {
        var content = UIContentUnavailableConfiguration.empty()
        content.text = "Rates didn’t load"
        content.secondaryText = message
        content.button = .borderedProminent()
        content.button.title = "Try again"
        content.button.cornerStyle = .capsule
        content.buttonProperties.primaryAction = UIAction { [weak self] _ in
            self?.loadRates()
        }
        tableView.backgroundView = UIContentUnavailableView(configuration: content)
    }

    private func makeNoResultsView() -> UIView {
        var content = UIContentUnavailableConfiguration.empty()
        content.text = "No currency matches “\(viewModel.search)”"
        content.secondaryText = "Search by code or name, like THB or baht."
        return UIContentUnavailableView(configuration: content)
    }
}

// MARK: - UITableViewDataSource

extension LatestRatesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filteredRates.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: RateCell.reuseId, for: indexPath)
        let row = indexPath.row
        (cell as? RateCell)?.configure(with: viewModel.filteredRates[row],
                                       isOpen: isOpen(row),
                                       showsSeparator: showsSeparator(row))
        return cell
    }

    private func isOpen(_ row: Int) -> Bool {
        viewModel.filteredRates[row].code == openCode
    }

    // No separators touching the open panel
    private func showsSeparator(_ row: Int) -> Bool {
        let isLast = row == viewModel.filteredRates.count - 1
        return !isLast && !isOpen(row) && !isOpen(row + 1)
    }
}

// MARK: - UITableViewDelegate

extension LatestRatesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        isOpen(indexPath.row) ? RateCell.openHeight : RateCell.closedHeight
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // VoiceOver reads "selected" from the cell's open state, not from the table
        tableView.deselectRow(at: indexPath, animated: false)

        let code = viewModel.filteredRates[indexPath.row].code
        openCode = openCode == code ? nil : code

        if UIAccessibility.isReduceMotionEnabled {
            UIView.performWithoutAnimation(updateOpenRow)
        } else {
            UIView.animate(withDuration: 0.3,
                           delay: 0,
                           options: [.curveEaseOut, .allowUserInteraction],
                           animations: updateOpenRow)
        }
    }

    private func updateOpenRow() {
        tableView.performBatchUpdates(nil)
        for case let cell as RateCell in tableView.visibleCells {
            guard let row = tableView.indexPath(for: cell)?.row else { continue }
            cell.setOpen(isOpen(row), showsSeparator: showsSeparator(row))
            cell.layoutIfNeeded()
        }
    }
}

// MARK: - UITextFieldDelegate

extension LatestRatesViewController: UITextFieldDelegate {

    func textFieldDidBeginEditing(_ textField: UITextField) {
        view.setNeedsLayout()
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        view.setNeedsLayout()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
