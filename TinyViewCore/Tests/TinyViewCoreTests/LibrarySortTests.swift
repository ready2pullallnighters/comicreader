import XCTest
@testable import TinyViewCore

final class LibrarySortTests: XCTestCase {
    func testRecentIsNewestFirst() {
        XCTAssertEqual(LibrarySort.recent.key, "lastOpened")
        XCTAssertFalse(LibrarySort.recent.ascending)
    }

    func testTitleIsAToZ() {
        XCTAssertEqual(LibrarySort.title.key, "title")
        XCTAssertTrue(LibrarySort.title.ascending)
    }

    func testStoredInUserDefaultsByRawValue() {
        XCTAssertEqual(LibrarySort(rawValue: "title"), .title)
        XCTAssertNil(LibrarySort(rawValue: "author"))
    }
}
