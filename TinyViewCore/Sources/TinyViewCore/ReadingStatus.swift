public enum ReadingStatus: String, CaseIterable, Identifiable {
    case reading
    case onHold
    case finished

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .reading: return "Reading"
        case .onHold: return "On hold"
        case .finished: return "Finished"
        }
    }

    /// Core Data stores the status as an optional String.
    /// A missing or unknown value counts as reading.
    public init(storedValue: String?) {
        self = ReadingStatus(rawValue: storedValue ?? "") ?? .reading
    }
}
