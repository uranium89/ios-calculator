import CalculatorCore
import SwiftData
import XCTest
@testable import CalculatorApp

final class SwiftDataHistoryStoreTests: XCTestCase {
    @MainActor
    func testAddDeleteAndClear() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: StoredHistoryEntry.self, configurations: configuration)
        let store = SwiftDataHistoryStore(modelContext: container.mainContext)

        try store.add(expression: "1+1", result: "2", mode: .basic)
        XCTAssertEqual(store.entries.count, 1)

        try store.add(expression: "2+2", result: "4", mode: .scientific)
        XCTAssertEqual(store.entries.count, 2)
        XCTAssertEqual(store.entries.first?.expression, "2+2")
        XCTAssertEqual(store.entries.first?.mode, .scientific)

        let id = try XCTUnwrap(store.entries.first?.id)
        try store.delete(id: id)
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertFalse(store.entries.contains { $0.id == id })

        try store.clearAll()
        XCTAssertTrue(store.entries.isEmpty)
    }

    @MainActor
    func testPrunesBeyondRetentionLimit() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: StoredHistoryEntry.self, configurations: configuration)
        let store = SwiftDataHistoryStore(modelContext: container.mainContext, retentionLimit: 3)

        for index in 0..<5 {
            try store.add(expression: "\(index)+1", result: "\(index + 1)", mode: .basic)
        }

        XCTAssertEqual(store.entries.count, 3)
        XCTAssertEqual(store.entries.map(\.expression).sorted(), ["2+1", "3+1", "4+1"])
    }
}
