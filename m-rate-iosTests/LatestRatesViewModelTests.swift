//
//  LatestRatesViewModelTests.swift
//  m-rate-iosTests
//

import XCTest
import OHHTTPStubs

@testable import m_rate_ios

final class LatestRatesViewModelTests: XCTestCase {

    private var viewModel: LatestRatesViewModel!

    override func setUp() {
        super.setUp()
        viewModel = LatestRatesViewModel()
    }

    override func tearDown() {
        HTTPStubs.removeAllStubs()
        super.tearDown()
    }

    private func load(_ rates: [String: String]) {
        stub(condition: isPath("/index.php/api/latest")) { _ in
            HTTPStubsResponse(
                jsonObject: ["timestamp": "1798099200", "rates": rates],
                statusCode: 200, headers: ["Content-Type": "application/json"]
            )
        }
        let loaded = expectation(description: "Rates loaded")
        viewModel.onUpdate = { loaded.fulfill() }
        viewModel.fetchLatest()
        wait(for: [loaded], timeout: 5)
        viewModel.onUpdate = nil
    }

    private var codes: [String] { viewModel.filteredRates.map(\.code) }

    func testDefaultOrderPutsMajorsFirstThenAlphabetical() {
        load(["THB": "61.81", "JPY": "1296.94", "AUD": "1368.26", "EUR": "2243.85", "USD": "2100.00"])
        XCTAssertEqual(codes, ["USD", "EUR", "JPY", "AUD", "THB"])
    }

    func testSortsByTheDisplayedRateForCurrenciesQuotedPerHundred() {
        // JPY is quoted as 1,296.94 per 100 yen, so one yen is worth less than one baht.
        load(["JPY": "1296.94", "THB": "61.81", "NZD": "1,130.64"])

        viewModel.applyFilter(search: "", filter: .highestRate)
        XCTAssertEqual(codes, ["NZD", "THB", "JPY"])

        viewModel.applyFilter(search: "", filter: .lowestRate)
        XCTAssertEqual(codes, ["JPY", "THB", "NZD"])
    }

    func testSearchMatchesCodeAndName() {
        load(["JPY": "1296.94", "THB": "61.81", "USD": "2100.00"])

        viewModel.applyFilter(search: "thb", filter: .none)
        XCTAssertEqual(codes, ["THB"])

        viewModel.applyFilter(search: " yen ", filter: .none)
        XCTAssertEqual(codes, ["JPY"])
    }

    func testSearchChosenBeforeLoadingIsKept() {
        viewModel.applyFilter(search: "usd", filter: .none)
        load(["THB": "61.81", "USD": "2100.00"])
        XCTAssertEqual(codes, ["USD"])
    }

    func testSkipsRatesThatAreNotNumbers() {
        load(["USD": "2100.00", "EUR": "-"])
        XCTAssertEqual(codes, ["USD"])
    }

    func testFormatting() {
        XCTAssertEqual(CurrencyRate(code: "USD", quoted: 2100).formattedKyat, "2,100.00")
        XCTAssertEqual(CurrencyRate(code: "USD", quoted: 2100).formattedPerTenThousandKyat, "4.76")
        XCTAssertEqual(CurrencyRate(code: "VND", quoted: 8.08).formattedKyat, "0.0808")
    }
}
