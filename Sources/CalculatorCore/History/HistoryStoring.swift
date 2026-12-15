import Foundation

/// Persistence boundary for calculation History.
@MainActor
public protocol HistoryStoring: AnyObject {
    var entries: [HistoryEntry] { get }
    func add(expression: String, result: String, mode: CalculatorMode) throws
    func delete(id: UUID) throws
    func clearAll() throws
}

/// In-memory History store for tests and previews.
@MainActor
public final class InMemoryHistoryStore: HistoryStoring {
    public private(set) var entries: [HistoryEntry]

    public init(entries: [HistoryEntry] = []) {
        self.entries = entries.sorted { $0.createdAt > $1.createdAt }
    }

    public func add(expression: String, result: String, mode: CalculatorMode) throws {
        entries.append(HistoryEntry(expression: expression, result: result, mode: mode))
        entries.sort { $0.createdAt > $1.createdAt }
    }

    public func delete(id: UUID) throws {
        entries.removeAll { $0.id == id }
    }

    public func clearAll() throws {
        entries.removeAll()
    }
}
