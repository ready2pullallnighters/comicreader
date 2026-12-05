import Foundation

public enum ComicPages {
    static let imageExtensions: Set<String> = ["jpg", "jpeg", "png", "gif", "webp", "heic"]

    /// Takes the file names inside a CBZ and returns just the page images, in reading order.
    /// Numbers sort as numbers, so "page2.jpg" comes before "page10.jpg".
    public static func orderedImageNames(_ names: [String]) -> [String] {
        names
            .filter(isPageImage)
            .sorted { $0.compare($1, options: [.numeric, .caseInsensitive]) == .orderedAscending }
    }

    static func isPageImage(_ name: String) -> Bool {
        let url = URL(fileURLWithPath: name)
        let isHidden = url.lastPathComponent.hasPrefix(".")
        let isMacJunk = name.hasPrefix("__MACOSX/")
        return !isHidden && !isMacJunk && imageExtensions.contains(url.pathExtension.lowercased())
    }
}
