import CalculatorCore
import Foundation
import Observation
import SwiftData

/// SwiftData-backed History store. Keeps at most `retentionLimit` entries,
/// newest first, and is always used from the main actor.
@MainActor
@Observable
final class SwiftDataHistoryStore: HistoryStoring {
    private(set) var entries: [HistoryEntry] = []

    private let modelContext: ModelContext
    private let retentionLimit: Int

    init(modelContext: ModelContext, retentionLimit: Int = 1000) {
        self.modelContext = modelContext
        self.retentionLimit = retentionLimit
        reload()
    }

    func add(expression: String, result: String, mode: CalculatorMode) throws {
        modelContext.insert(StoredHistoryEntry(expression: expression, result: result, mode: mode))
        try modelContext.save()
        try pruneOverflow()
        reload()
    }

    func delete(id: UUID) throws {
        let stored = try modelContext.fetch(FetchDescriptor<StoredHistoryEntry>())
        for entry in stored where entry.id == id {
            modelContext.delete(entry)
        }
        try modelContext.save()
        reload()
    }

    func clearAll() throws {
        try modelContext.delete(model: StoredHistoryEntry.self)
        try modelContext.save()
        reload()
    }

    private func reload() {
        let descriptor = FetchDescriptor<StoredHistoryEntry>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let stored = (try? modelContext.fetch(descriptor)) ?? []
        entries = stored.map { $0.toDomainEntry() }
    }

    private func pruneOverflow() throws {
        let descriptor = FetchDescriptor<StoredHistoryEntry>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let stored = try modelContext.fetch(descriptor)
        guard stored.count > retentionLimit else { return }
        for entry in stored.dropFirst(retentionLimit) {
            modelContext.delete(entry)
        }
        try modelContext.save()
    }
}
