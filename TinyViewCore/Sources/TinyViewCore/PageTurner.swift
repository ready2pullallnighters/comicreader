public enum SwipeDirection {
    case left
    case right
}

public enum PageTurner {
    /// The page to show after a swipe. Pages are numbered from 1 and never go past either end.
    /// Normally a left swipe goes forward. In right-to-left (manga) mode a right swipe goes forward.
    public static func page(after swipe: SwipeDirection, from currentPage: Int, pageCount: Int, rightToLeft: Bool) -> Int {
        guard pageCount > 0 else { return 0 }
        let goesForward = (swipe == .left) != rightToLeft
        let next = goesForward ? currentPage + 1 : currentPage - 1
        return min(max(next, 1), pageCount)
    }
}
