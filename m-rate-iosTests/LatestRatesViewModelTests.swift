//
//  LatestRatesViewModelTests.swift
//  m-rate-iosTests
//

import XCTest
import OHHTTPStubs

@testable import m_rate_ios

final class LatestRatesViewModelTests: XCTestCase {

    private var viewModel: LatestRatesViewModel!
    private var codes: [String] { viewModel.filteredRates.map(\.code) }

    override func setUp() {
        super.setUp()
        viewModel = LatestRatesViewModel()
    }

    override func tearDown() {
        HTTPStubs.removeAllStubs()
        viewModel = nil
        super.tearDown()
    }

    // MARK: - Sorting

    func testDefaultOrderPutsMajorsFirstThenAlphabetical() {
        load(["THB": "61.81", "JPY": "1296.94", "AUD": "1368.26", "EUR": "2243.85", "USD": "2100.00"])
        XCTAssertEqual(codes, ["USD", "EUR", "JPY", "AUD", "THB"])
    }

    func testAlphabeticalOrder() {
        load(["THB": "61.81", "USD": "2100.00", "AUD": "1368.26"])

        viewModel.applyFilter(search: "", filter: .alphabetical)
        XCTAssertEqual(codes, ["AUD", "THB", "USD"])
    }

    func testSortsByTheDisplayedRateForCurrenciesQuotedPerHundred() {
        // JPY comes per 100 yen, so 1 yen is worth less than 1 baht
        load(["JPY": "1296.94", "THB": "61.81", "NZD": "1,130.64"])

        viewModel.applyFilter(search: "", filter: .highestRate)
        XCTAssertEqual(codes, ["NZD", "THB", "JPY"])

        viewModel.applyFilter(search: "", filter: .lowestRate)
        XCTAssertEqual(codes, ["JPY", "THB", "NZD"])
    }

    // MARK: - Search

    func testSearchMatchesCodeAndName() {
        load(["JPY": "1296.94", "THB": "61.81", "USD": "2100.00"])

        viewModel.applyFilter(search: "thb", filter: .major)
        XCTAssertEqual(codes, ["THB"])

        viewModel.applyFilter(search: " yen ", filter: .major)
        XCTAssertEqual(codes, ["JPY"])
    }

    func testSearchChosenBeforeLoadingIsKept() {
        viewModel.applyFilter(search: "usd", filter: .major)
        load(["THB": "61.81", "USD": "2100.00"])
        XCTAssertEqual(codes, ["USD"])
    }

    // MARK: - Parsing

    func testSkipsRatesThatAreNotNumbers() {
        load(["USD": "2100.00", "EUR": "-"])
        XCTAssertEqual(codes, ["USD"])
    }

    func testNoUsableRatesIsAnError() {
        stubLatest(rates: ["EUR": "-"])
        let failed = expectation(description: "Error reported")
        viewModel.onUpdate = { XCTFail("Nothing to show") }
        viewModel.onError = { _ in failed.fulfill() }

        viewModel.fetchLatest()

        wait(for: [failed], timeout: 5)
        XCTAssertNil(viewModel.ratesDate)
    }

    func testRatesDateIsInYangonTime() {
        // 23 December 18:00 UTC is already the 24th in Yangon
        load(["USD": "2100.00"], timestamp: "1798048800")
        XCTAssertEqual(viewModel.ratesDate, "24 December 2026")
    }

    func testFormatting() {
        XCTAssertEqual(CurrencyRate(code: "USD", quoted: 2100).formattedKyat, "2,100.00")
        XCTAssertEqual(CurrencyRate(code: "USD", quoted: 2100).formattedPerTenThousandKyat, "4.76")
        XCTAssertEqual(CurrencyRate(code: "VND", quoted: 8.08).formattedKyat, "0.0808")
    }

    // MARK: - Helpers

    private func stubLatest(rates: [String: String], timestamp: String = "1798099200") {
        stub(condition: isPath("/index.php/api/latest")) { _ in
            HTTPStubsResponse(jsonObject: ["timestamp": timestamp, "rates": rates],
                              statusCode: 200,
                              headers: ["Content-Type": "application/json"])
        }
    }

    private func load(_ rates: [String: String], timestamp: String = "1798099200") {
        stubLatest(rates: rates, timestamp: timestamp)
        let loaded = expectation(description: "Rates loaded")
        viewModel.onUpdate = { loaded.fulfill() }
        viewModel.fetchLatest()
        wait(for: [loaded], timeout: 5)
        viewModel.onUpdate = nil
    }
}
