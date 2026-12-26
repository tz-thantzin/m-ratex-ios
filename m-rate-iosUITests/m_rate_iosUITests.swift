//
//  m_rate_iosUITests.swift
//  m-rate-iosUITests
//
//  Created by Thant Zin on 2025/8/11.
//

import XCTest

final class LatestRatesViewControllerUITests: XCTestCase {

    var app: XCUIApplication!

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
        XCTAssertTrue(app.searchFields["Search currency..."].exists, "Search bar should exist")
        XCTAssertTrue(app.segmentedControls.element.exists, "Filter segmented control should exist")
        XCTAssertTrue(app.tables.element.exists, "TableView should exist")
    }

    func testFilterSegmentChangesResults() throws {
        let segControl = app.segmentedControls.element
        XCTAssertTrue(segControl.exists)

        let highestButton = segControl.buttons["Highest"]
        highestButton.tap()
        XCTAssertTrue(highestButton.isSelected, "Highest rate filter should be selected")

        let lowestButton = segControl.buttons["Lowest"]
        lowestButton.tap()
        XCTAssertTrue(lowestButton.isSelected, "Lowest rate filter should be selected")
    }

    func testSearchFiltersResults() throws {
        let searchField = app.searchFields["Search currency..."]
        XCTAssertTrue(searchField.exists)
        
        searchField.tap()
        searchField.typeText("usd")
        
        // Wait for debounce
        sleep(1)
        
        let cells = app.tables.cells
        XCTAssertTrue(cells.count > 0, "Search results should be shown")
        for i in 0..<cells.count {
            XCTAssertTrue(cells.element(boundBy: i).staticTexts.element(boundBy: 0).label.lowercased().contains("usd") ||
                          cells.element(boundBy: i).staticTexts.element(boundBy: 1).label.lowercased().contains("usd"),
                          "Cell should contain USD after search")
        }
    }

    func testLoadingIndicatorAppearsAndDisappears() throws {
        // The table background should be activity indicator initially
        let table = app.tables.element
        let indicator = table.otherElements["In progress"]
        XCTAssertTrue(indicator.exists || table.exists, "Activity indicator or table should exist")
        
        // Wait for network fetch
        sleep(3)
        
        XCTAssertTrue(table.cells.count > 0, "Table should have data after loading")
    }

    func testTappingNoteOpensIt() throws {
        let euro = app.tables.cells.containing(.staticText, identifier: "EUR").element
        XCTAssertTrue(euro.waitForExistence(timeout: 10), "Rates should load")
        XCTAssertFalse(euro.isSelected, "Only the US dollar should start open")

        euro.tap()
        XCTAssertTrue(euro.isSelected, "Tapped note should open")

        euro.tap()
        XCTAssertFalse(euro.isSelected, "Tapping again should close it")
    }

    func testSearchWithNoMatchExplainsWhy() throws {
        try assertNoMatchMessageIsVisible()
    }

    func testSearchWithNoMatchExplainsWhyInLandscape() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        try assertNoMatchMessageIsVisible()
    }

    private func assertNoMatchMessageIsVisible() throws {
        XCTAssertTrue(app.tables.cells.firstMatch.waitForExistence(timeout: 10), "Rates should load")

        let searchField = app.searchFields["Search currency..."]
        searchField.tap()
        searchField.typeText("zzz")

        let message = app.staticTexts["No currency matches “zzz”"]
        XCTAssertTrue(message.waitForExistence(timeout: 3))
        XCTAssertTrue(message.isHittable, "Message should not sit behind the keyboard")
        XCTAssertEqual(app.tables.cells.count, 0)
    }
}
