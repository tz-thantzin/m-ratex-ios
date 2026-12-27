//
//  m_rate_iosUITests.swift
//  m-rate-iosUITests
//
//  Created by Thant Zin on 2025/8/11.
//

import XCTest

final class LatestRatesViewControllerUITests: XCTestCase {

    private var app: XCUIApplication!
    private var searchField: XCUIElement { app.searchFields["Search currency..."] }
    private var cells: XCUIElementQuery { app.tables.cells }

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
        app = nil
    }

    func testInitialUIElementsExist() throws {
        XCTAssertTrue(app.staticTexts["M-Ratex"].exists, "Title should be visible")
        XCTAssertTrue(searchField.exists, "Search bar should exist")
        XCTAssertTrue(app.segmentedControls.element.exists, "Filter segmented control should exist")
        XCTAssertTrue(app.tables.element.exists, "TableView should exist")
    }

    func testRatesLoad() throws {
        waitForRates()
        XCTAssertFalse(app.activityIndicators.element.exists, "Spinner should go away once rates load")
    }

    func testFilterSegmentChangesResults() throws {
        waitForRates()
        let segments = app.segmentedControls.element

        segments.buttons["Highest"].tap()
        XCTAssertTrue(segments.buttons["Highest"].isSelected)
        let highest = cells.firstMatch.label

        segments.buttons["Lowest"].tap()
        XCTAssertTrue(segments.buttons["Lowest"].isSelected)
        XCTAssertNotEqual(cells.firstMatch.label, highest, "Order should change")
    }

    func testSearchFiltersResults() throws {
        waitForRates()
        searchField.tap()
        searchField.typeText("usd")

        let singleResult = expectation(for: NSPredicate(format: "count == 1"), evaluatedWith: cells)
        wait(for: [singleResult], timeout: 5)
        XCTAssertTrue(cells.staticTexts["USD"].exists)
    }

    func testTappingRowOpensIt() throws {
        waitForRates()
        let euro = cells.containing(.staticText, identifier: "EUR").element
        XCTAssertFalse(euro.isSelected, "Only USD should start open")

        euro.tap()
        XCTAssertTrue(euro.isSelected)

        euro.tap()
        XCTAssertFalse(euro.isSelected, "Second tap should close it")
    }

    func testSearchWithNoMatchExplainsWhy() throws {
        assertNoMatchMessageIsVisible()
    }

    func testSearchWithNoMatchExplainsWhyInLandscape() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        assertNoMatchMessageIsVisible()
    }

    // MARK: - Helpers

    private func waitForRates(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(cells.firstMatch.waitForExistence(timeout: 10), "Rates should load", file: file, line: line)
    }

    private func assertNoMatchMessageIsVisible(file: StaticString = #filePath, line: UInt = #line) {
        waitForRates(file: file, line: line)
        searchField.tap()
        searchField.typeText("zzz")

        let message = app.staticTexts["No currency matches “zzz”"]
        XCTAssertTrue(message.waitForExistence(timeout: 3), file: file, line: line)
        XCTAssertTrue(message.isHittable, "Message should not sit behind the keyboard", file: file, line: line)
        XCTAssertEqual(cells.count, 0, file: file, line: line)
    }
}
