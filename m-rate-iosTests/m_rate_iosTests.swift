//
//  APIClientTests.swift
//  m-rate-iosTests
//
//  Created by Thant Zin on 2025/8/12.
//

import XCTest
import OHHTTPStubs

@testable import m_rate_ios // Replace with your app target name

final class APIClientTests: XCTestCase {

    override func tearDown() {
        HTTPStubs.removeAllStubs()
        super.tearDown()
    }

    func testFetchLatest_Success() {
        // Given: valid JSON from CBM API
        let json: [String: Any] = [
            "timestamp": "2025-08-11 10:00:00",
            "rates": [
                "USD": "2100.0",
                "EUR": "2250.5"
            ]
        ]

        stub(condition: isPath("/index.php/api/latest")) { _ in
            return HTTPStubsResponse(jsonObject: json, statusCode: 200, headers: ["Content-Type": "application/json"])
        }

        let expectation = self.expectation(description: "Success response")

        APIClient.shared.fetchLatest { result in
            switch result {
            case .success(let forex):
                XCTAssertEqual(forex.timestamp, "2025-08-11 10:00:00")
                XCTAssertEqual(forex.rates["USD"], "2100.0")
                XCTAssertEqual(forex.rates["EUR"], "2250.5")
            case .failure(let error):
                XCTFail("Expected success, got \(error)")
            }
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2)
    }

    func testFetchLatest_DecodingError() {
        // Given: JSON that doesn't match ForexModel (timestamp missing)
        let invalidJSON: [String: Any] = [
            "date": "2025-08-11", // wrong key
            "rates": ["USD": "2100.0"]
        ]

        stub(condition: isPath("/index.php/api/latest")) { _ in
            return HTTPStubsResponse(jsonObject: invalidJSON, statusCode: 200, headers: ["Content-Type": "application/json"])
        }

        let expectation = self.expectation(description: "Decoding error")

        APIClient.shared.fetchLatest { result in
            switch result {
            case .success:
                XCTFail("Expected decodingError")
            case .failure(let error):
                XCTAssertEqual(error, .decodingError)
            }
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2)
    }

    func testFetchLatest_ServerError() {
        // Given: HTTP 500 error
        stub(condition: isPath("/index.php/api/latest")) { _ in
            return HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil)
        }

        let expectation = self.expectation(description: "Server error")

        APIClient.shared.fetchLatest { result in
            switch result {
            case .success:
                XCTFail("Expected serverError")
            case .failure(let error):
                XCTAssertEqual(error, .serverError)
            }
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2)
    }

    func testFetchLatest_UnknownError() {
        // Given: Simulate network failure
        stub(condition: isPath("/index.php/api/latest")) { _ in
            let error = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet, userInfo: nil)
            return HTTPStubsResponse(error: error)
        }

        let expectation = self.expectation(description: "Unknown error")

        APIClient.shared.fetchLatest { result in
            switch result {
            case .success:
                XCTFail("Expected unknown error")
            case .failure(let error):
                // Since NetworkError.unknown is not Equatable with error inside, just check case
                if case .unknown = error {
                    XCTAssertTrue(true)
                } else {
                    XCTFail("Expected unknown, got \(error)")
                }
            }
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2)
    }
}
