//
//  LatestRatesViewController.swift
//  m-rate-ios
//
//  Created by Thant Zin on 2025/8/12.
//

import UIKit
private var debounceWorkItem: DispatchWorkItem?

class LatestRatesViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filterSegment: UISegmentedControl! // None / Alphabetical / Highest / Lowest
    @IBOutlet weak var ratesAsOfLabel: UILabel!
    
    private let viewModel = LatestRatesViewModel()
    
    private var currentFilter: FilterOption = .none
    var searchText: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "CBM Forex Rates"
        setupSearch()
        configureSegments()
        setupBindings() //Rates as of: {Date}
        setupTable()
        
        // initial fetch
        showLoadingIndicator()
        viewModel.fetchLatest()
    }
    
    
    private func setupSearch() {
        searchBar.delegate = self
        searchBar.placeholder = "Search currency..."
        searchBar.searchTextField.backgroundColor = .clear
        searchBar.searchTextField.layer.backgroundColor = UIColor.clear.cgColor
    }
    
    private func configureSegments() {
        filterSegment.removeAllSegments()
        let titles = ["None", "Alphabetical", "Highest", "Lowest"]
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
    }
    
    private func setupBindings() {
        viewModel.onUpdate = { [weak self] in
            guard let self = self else { return }
            self.hideLoadingIndicator()
            if let ts = self.viewModel.forex?.timestamp {
                self.ratesAsOfLabel.text = "Rates as of: \(self.formatTimestamp(ts))"
            }
            self.tableView.reloadData()
        }
        
        viewModel.onError = { [weak self] error in
            guard let self = self else { return }
            self.hideLoadingIndicator()
            self.showError(error)
        }
    }
    
    private func setupTable() {
        tableView.register(UINib(nibName: "RateCell", bundle: nil), forCellReuseIdentifier: RateCell.reuseId)
        tableView.dataSource = self
        tableView.delegate = self
        
        tableView.rowHeight = 80
    }
    
    private func showLoadingIndicator() {
        // small loading indicator in table area
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()
        tableView.backgroundView = indicator
    }
    
    private func hideLoadingIndicator() {
        tableView.backgroundView = nil
    }
    
    private func showError(_ message: String) {
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.textColor = .systemRed
        tableView.backgroundView = label
        tableView.reloadData()
    }
    
    private func formatTimestamp(_ value: String) -> String {
        // if timestamp is unix seconds as string
        if let t = Double(value) {
            let date = Date(timeIntervalSince1970: t)
            let fmt = DateFormatter()
            fmt.dateFormat = "dd/MM/yyyy"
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
        let item = viewModel.filteredRates[indexPath.row]
        cell.configure(code: item.code, rate: item.rate)
        return cell
    }
}

// MARK: SearchBar datasource
extension LatestRatesViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        debounceWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.viewModel.applyFilter(search: self?.searchText ?? "", filter: self?.currentFilter ?? .none)
        }
        debounceWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: workItem)
    }
}
