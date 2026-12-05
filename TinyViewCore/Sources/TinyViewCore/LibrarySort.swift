/// The "Sort books by" setting. The app turns it into the fetch request's sort descriptor:
/// `NSSortDescriptor(key: sort.key, ascending: sort.ascending)`
public enum LibrarySort: String, CaseIterable, Identifiable {
    case recent
    case title

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .recent: return "Recent"
        case .title: return "Title"
        }
    }

    /// The Core Data attribute to sort on.
    public var key: String {
        switch self {
        case .recent: return "lastOpened"
        case .title: return "title"
        }
    }

    /// Newest first for Recent, A to Z for Title.
    public var ascending: Bool {
        self == .title
    }
}
