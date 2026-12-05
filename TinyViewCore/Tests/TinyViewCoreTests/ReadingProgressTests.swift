import XCTest
@testable import TinyViewCore

final class ReadingProgressTests: XCTestCase {
    func testPercentAndLabels() {
        let progress = ReadingProgress(currentPage: 48, pageCount: 160)
        XCTAssertEqual(progress.percent, 30)
        XCTAssertEqual(progress.summary, "30%")
        XCTAssertEqual(progress.pageLabel, "Page 48 of 160")
    }

    func testNotStarted() {
        let progress = ReadingProgress(currentPage: 0, pageCount: 120)
        XCTAssertFalse(progress.isStarted)
        XCTAssertEqual(progress.summary, "Not started")
        XCTAssertEqual(progress.pageLabel, "Page 1 of 120")
    }

    func testFinished() {
        let progress = ReadingProgress(currentPage: 90, pageCount: 90)
        XCTAssertTrue(progress.isFinished)
        XCTAssertEqual(progress.fraction, 1)
        XCTAssertEqual(progress.summary, "Finished")
    }

    func testPageIsKeptInRange() {
        XCTAssertEqual(ReadingProgress(currentPage: 500, pageCount: 160).currentPage, 160)
        XCTAssertEqual(ReadingProgress(currentPage: -3, pageCount: 160).currentPage, 0)
    }

    func testEmptyBookDoesNotDivideByZero() {
        let progress = ReadingProgress(currentPage: 0, pageCount: 0)
        XCTAssertEqual(progress.fraction, 0)
        XCTAssertEqual(progress.pageLabel, "No pages")
    }
}
