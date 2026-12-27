//
//  APIClientTests.swift
//  m-rate-iosTests
//
//  Created by Thant Zin on 2025/8/12.
//

import XCTest
import OHHTTPStubs

@testable import m_rate_ios

final class APIClientTests: XCTestCase {

    override func tearDown() {
        HTTPStubs.removeAllStubs()
        super.tearDown()
    }

    func testFetchLatest_Success() throws {
        stubLatest(json: [
            "timestamp": "2025-08-11 10:00:00",
            "rates": ["USD": "2100.0", "EUR": "2250.5"]
        ])

        let forex = try fetchLatest().get()

        XCTAssertEqual(forex.timestamp, "2025-08-11 10:00:00")
        XCTAssertEqual(forex.rates, ["USD": "2100.0", "EUR": "2250.5"])
    }

    func testFetchLatest_DecodingError() {
        // timestamp is missing
        stubLatest(json: ["date": "2025-08-11", "rates": ["USD": "2100.0"]])

        assertFailure(fetchLatest(), .decodingError)
    }

    func testFetchLatest_ServerError() {
        stubLatest(HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil))

        assertFailure(fetchLatest(), .serverError)
    }

    func testFetchLatest_UnknownError() {
        let offline = URLError(.notConnectedToInternet)
        stubLatest(HTTPStubsResponse(error: offline))

        assertFailure(fetchLatest(), .unknown(offline))
    }

    // MARK: - Helpers

    private func stubLatest(json: [String: Any]) {
        stubLatest(HTTPStubsResponse(jsonObject: json,
                                     statusCode: 200,
                                     headers: ["Content-Type": "application/json"]))
    }

    private func stubLatest(_ response: HTTPStubsResponse) {
        stub(condition: isPath("/index.php/api/latest")) { _ in response }
    }

    private func fetchLatest() -> Result<ForexModel, NetworkError> {
        let finished = expectation(description: "Request finished")
        var output: Result<ForexModel, NetworkError>!
        APIClient.shared.fetchLatest { result in
            XCTAssertTrue(Thread.isMainThread)
            output = result
            finished.fulfill()
        }
        waitForExpectations(timeout: 2)
        return output
    }

    private func assertFailure(_ result: Result<ForexModel, NetworkError>,
                               _ expected: NetworkError,
                               file: StaticString = #filePath,
                               line: UInt = #line) {
        switch result {
        case .success:
            XCTFail("Expected \(expected)", file: file, line: line)
        case .failure(let error):
            XCTAssertEqual(error, expected, file: file, line: line)
        }
    }
}
