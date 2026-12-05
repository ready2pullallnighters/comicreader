public struct ReadingProgress: Equatable {
    /// 0 means the book has never been opened. Pages are numbered from 1.
    public let currentPage: Int
    public let pageCount: Int

    public init(currentPage: Int, pageCount: Int) {
        self.pageCount = max(pageCount, 0)
        self.currentPage = min(max(currentPage, 0), self.pageCount)
    }

    public var fraction: Double {
        guard pageCount > 0 else { return 0 }
        return Double(currentPage) / Double(pageCount)
    }

    public var percent: Int {
        Int((fraction * 100).rounded())
    }

    public var isStarted: Bool { currentPage > 0 }

    public var isFinished: Bool { pageCount > 0 && currentPage == pageCount }

    /// Text next to the progress bar in the library list.
    public var summary: String {
        if isFinished { return "Finished" }
        if !isStarted { return "Not started" }
        return "\(percent)%"
    }

    /// Text above the reader's slider, like "Page 48 of 160".
    public var pageLabel: String {
        guard pageCount > 0 else { return "No pages" }
        return "Page \(max(currentPage, 1)) of \(pageCount)"
    }
}
