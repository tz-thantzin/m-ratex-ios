//
//  LatestRatesViewController.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//

import UIKit
private var debounceWorkItem: DispatchWorkItem?

class LatestRatesViewController: UIViewController {
    @IBOutlet weak var titleStack: UIStackView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var ratesAsOfLabel: UILabel!
    @IBOutlet weak var controlsStack: UIStackView!
    @IBOutlet weak var filterSegment: UISegmentedControl! // Major / A–Z / Highest / Lowest
    @IBOutlet weak var tableView: UITableView!
    
    // Built in code: a search field loaded from a storyboard loses its icon and fill.
    private let searchField = UISearchTextField()
    private let viewModel = LatestRatesViewModel()
    
    private var currentFilter: FilterOption = .none
    private var openCode: String? = "USD"
    var searchText: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupHeader()
        setupSearch()
        configureSegments()
        setupBindings()
        setupTable()
        
        loadRates()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // Landscape phones are short: search and sort share a line, and the title
        // makes way for results while the keyboard is up.
        let isShort = traitCollection.verticalSizeClass == .compact
        controlsStack.axis = isShort ? .horizontal : .vertical
        titleStack.isHidden = isShort && searchField.isEditing
    }
    
    private func loadRates() {
        showLoadingIndicator()
        viewModel.fetchLatest()
    }
    
    private func setupHeader() {
        view.maximumContentSizeCategory = .accessibilityLarge
        titleLabel.font = .scaled(size: 28, weight: .bold, textStyle: .title1)
        ratesAsOfLabel.textColor = .supportingText
        titleLabel.adjustsFontForContentSizeCategory = true
        ratesAsOfLabel.text = "Central Bank of Myanmar"
    }
    
    private func setupSearch() {
        controlsStack.insertArrangedSubview(searchField, at: 0)
        searchField.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        searchField.delegate = self
        searchField.placeholder = "Search currency..."
        searchField.font = .preferredFont(forTextStyle: .body)
        searchField.adjustsFontForContentSizeCategory = true
        searchField.autocapitalizationType = .none
        searchField.autocorrectionType = .no
        searchField.returnKeyType = .search
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        // Outside a search bar the field reads as plain text unless told otherwise.
        searchField.accessibilityTraits.insert(.searchField)
        searchField.accessibilityLabel = searchField.placeholder
    }
    
    private func configureSegments() {
        filterSegment.removeAllSegments()
        let titles = ["Major", "A–Z", "Highest", "Lowest"]
        for (i, t) in titles.enumerated() {
            filterSegment.insertSegment(withTitle: t, at: i, animated: false)
        } 
        filterSegment.selectedSegmentIndex = 0
        filterSegment.addTarget(self, action: #selector(filterChanged(_:)), for: .valueChanged)
    }
    
    @objc private func filterChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 1: currentFilter = .alphabetical
        case 2: currentFilter = .highestRate
        case 3: currentFilter = .lowestRate
        default: currentFilter = .none
        }
        viewModel.applyFilter(search: searchText, filter: currentFilter)
        if !viewModel.filteredRates.isEmpty {
            tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        }
    }
    
    private func setupBindings() {
        viewModel.onUpdate = { [weak self] in
            guard let self = self, let forex = self.viewModel.forex else { return }
            self.ratesAsOfLabel.text = "Central Bank of Myanmar, \(self.formatTimestamp(forex.timestamp))"
            self.showEmptySearchIfNeeded()
            self.tableView.reloadData()
        }
        
        viewModel.onError = { [weak self] message in
            self?.showError(message)
        }
    }
    
    private func setupTable() {
        tableView.register(RateCell.self, forCellReuseIdentifier: RateCell.reuseId)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 16, right: 0)
        tableView.contentInsetAdjustmentBehavior = .always
        
        // Row heights follow the text size, so they need recalculating when it changes.
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _) in
            self.tableView.reloadData()
        }
        
        // Ends the list at the keyboard while searching, otherwise at the screen edge.
        view.keyboardLayoutGuide.usesBottomSafeArea = false
        tableView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor).isActive = true
    }
    
    // MARK: States
    
    private func showLoadingIndicator() {
        // small loading indicator in table area
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()
        tableView.backgroundView = indicator
    }
    
    private func showError(_ message: String) {
        var content = UIContentUnavailableConfiguration.empty()
        content.text = "Rates didn’t load"
        content.secondaryText = message
        content.button = .borderedProminent()
        content.button.title = "Try again"
        content.button.cornerStyle = .capsule
        content.buttonProperties.primaryAction = UIAction { [weak self] _ in self?.loadRates() }
        tableView.backgroundView = UIContentUnavailableView(configuration: content)
    }
    
    private func showEmptySearchIfNeeded() {
        guard viewModel.filteredRates.isEmpty else {
            tableView.backgroundView = nil
            return
        }
        var content = UIContentUnavailableConfiguration.empty()
        content.text = "No currency matches “\(searchText)”"
        content.secondaryText = "Search by code or name, like THB or baht."
        tableView.backgroundView = UIContentUnavailableView(configuration: content)
    }
    
    private func formatTimestamp(_ value: String) -> String {
        // if timestamp is unix seconds as string
        if let t = Double(value) {
            let date = Date(timeIntervalSince1970: t)
            let fmt = DateFormatter()
            fmt.locale = Locale(identifier: "en_GB")
            fmt.timeZone = TimeZone(identifier: "Asia/Yangon")
            fmt.dateFormat = "d MMMM yyyy"
            return fmt.string(from: date)
        }
        return value
    }
    
}

// MARK: Table datasource
extension LatestRatesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredRates.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableView.dequeueReusableCell(withIdentifier: RateCell.reuseId, for: indexPath) as? RateCell else {
            return UITableViewCell()
        }
        let row = indexPath.row
        cell.configure(with: viewModel.filteredRates[row], isOpen: isOpen(row), showsSeparator: showsSeparator(row))
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        isOpen(indexPath.row) ? RateCell.openHeight : RateCell.closedHeight
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // The cell reports open as selected, so the table must not keep its own selection.
        tableView.deselectRow(at: indexPath, animated: false)
        let code = viewModel.filteredRates[indexPath.row].code
        openCode = openCode == code ? nil : code
        
        let update = {
            tableView.performBatchUpdates(nil)
            for case let cell as RateCell in tableView.visibleCells {
                guard let row = tableView.indexPath(for: cell)?.row else { continue }
                cell.setOpen(self.isOpen(row), showsSeparator: self.showsSeparator(row))
                cell.layoutIfNeeded()
            }
        }
        if UIAccessibility.isReduceMotionEnabled {
            UIView.performWithoutAnimation(update)
        } else {
            UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut, .allowUserInteraction],
                           animations: update)
        }
    }
    
    private func isOpen(_ row: Int) -> Bool {
        viewModel.filteredRates[row].code == openCode
    }
    
    /// The open panel sets itself apart, so no lines touch it.
    private func showsSeparator(_ row: Int) -> Bool {
        let isLast = row == viewModel.filteredRates.count - 1
        return !isLast && !isOpen(row) && !isOpen(row + 1)
    }
}

// MARK: Search
extension LatestRatesViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        view.setNeedsLayout()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        view.setNeedsLayout()
    }
    
    @objc private func searchChanged() {
        searchText = searchField.text ?? ""
        debounceWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.viewModel.applyFilter(search: self?.searchText ?? "", filter: self?.currentFilter ?? .none)
        }
        debounceWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
