import XCTest
@testable import TinyViewCore

final class ComicPagesTests: XCTestCase {
    func testNumbersSortAsNumbers() {
        let names = ["page10.jpg", "page2.jpg", "page1.jpg"]
        XCTAssertEqual(ComicPages.orderedImageNames(names), ["page1.jpg", "page2.jpg", "page10.jpg"])
    }

    func testSkipsNonImagesAndJunk() {
        let names = [
            "ComicInfo.xml",
            "__MACOSX/._page1.jpg",
            ".DS_Store",
            "chapter1/.hidden.png",
            "chapter1/Page1.PNG",
        ]
        XCTAssertEqual(ComicPages.orderedImageNames(names), ["chapter1/Page1.PNG"])
    }

    func testFoldersKeepTheirOrder() {
        let names = ["ch2/01.jpg", "ch1/02.jpg", "ch1/01.jpg"]
        XCTAssertEqual(ComicPages.orderedImageNames(names), ["ch1/01.jpg", "ch1/02.jpg", "ch2/01.jpg"])
    }
}
