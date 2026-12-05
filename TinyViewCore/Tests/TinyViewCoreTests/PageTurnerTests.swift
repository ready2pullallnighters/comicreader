import XCTest
@testable import TinyViewCore

final class PageTurnerTests: XCTestCase {
    func testLeftToRight() {
        XCTAssertEqual(PageTurner.page(after: .left, from: 5, pageCount: 10, rightToLeft: false), 6)
        XCTAssertEqual(PageTurner.page(after: .right, from: 5, pageCount: 10, rightToLeft: false), 4)
    }

    func testRightToLeftForManga() {
        XCTAssertEqual(PageTurner.page(after: .right, from: 5, pageCount: 10, rightToLeft: true), 6)
        XCTAssertEqual(PageTurner.page(after: .left, from: 5, pageCount: 10, rightToLeft: true), 4)
    }

    func testStopsAtEnds() {
        XCTAssertEqual(PageTurner.page(after: .left, from: 10, pageCount: 10, rightToLeft: false), 10)
        XCTAssertEqual(PageTurner.page(after: .right, from: 1, pageCount: 10, rightToLeft: false), 1)
    }

    func testUnopenedBookStartsOnPageOne() {
        XCTAssertEqual(PageTurner.page(after: .left, from: 0, pageCount: 10, rightToLeft: false), 1)
    }
}
