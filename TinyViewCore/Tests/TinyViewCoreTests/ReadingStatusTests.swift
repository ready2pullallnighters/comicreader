import XCTest
@testable import TinyViewCore

final class ReadingStatusTests: XCTestCase {
    func testStoredValueRoundTrips() {
        for status in ReadingStatus.allCases {
            XCTAssertEqual(ReadingStatus(storedValue: status.rawValue), status)
        }
    }

    func testMissingOrUnknownValueIsReading() {
        XCTAssertEqual(ReadingStatus(storedValue: nil), .reading)
        XCTAssertEqual(ReadingStatus(storedValue: "banana"), .reading)
    }

    func testTitlesMatchTheDesign() {
        XCTAssertEqual(ReadingStatus.allCases.map(\.title), ["Reading", "On hold", "Finished"])
    }
}
