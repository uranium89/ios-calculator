import Foundation
import XCTest
@testable import CalculatorCore

final class HistoryGrouperTests: XCTestCase {
    private let calendar = Calendar(identifier: .gregorian)

    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12))!
    }

    private func entry(daysAgo: Int, id: UUID = UUID()) -> HistoryEntry {
        HistoryEntry(
            id: id,
            expression: "1+1",
            result: "2",
            mode: .basic,
            createdAt: calendar.date(byAdding: .day, value: -daysAgo, to: now)!
        )
    }

    func testGroupsIntoBuckets() {
        let todayEntry = entry(daysAgo: 0)
        let yesterday = entry(daysAgo: 1)
        let sixDaysAgo = entry(daysAgo: 6)
        let eightDaysAgo = entry(daysAgo: 8)

        let sections = HistoryGrouper.group(
            [eightDaysAgo, sixDaysAgo, todayEntry, yesterday],
            relativeTo: now,
            calendar: calendar
        )

        XCTAssertEqual(sections.map(\.bucket), [.today, .previousSevenDays, .earlier])
        XCTAssertEqual(sections[0].entries.map(\.id), [todayEntry.id])
        XCTAssertEqual(sections[1].entries.map(\.id), [yesterday.id, sixDaysAgo.id])
        XCTAssertEqual(sections[2].entries.map(\.id), [eightDaysAgo.id])
    }

    func testOmitsEmptyBuckets() {
        let sections = HistoryGrouper.group([entry(daysAgo: 0)], relativeTo: now, calendar: calendar)
        XCTAssertEqual(sections.count, 1)
        XCTAssertEqual(sections.first?.bucket, .today)
    }

    func testSevenDayBoundary() {
        XCTAssertEqual(
            HistoryGrouper.bucket(for: entry(daysAgo: 7).createdAt, relativeTo: now, calendar: calendar),
            .previousSevenDays
        )
        XCTAssertEqual(
            HistoryGrouper.bucket(for: entry(daysAgo: 8).createdAt, relativeTo: now, calendar: calendar),
            .earlier
        )
    }

    func testEmptyInputProducesNoSections() {
        XCTAssertTrue(HistoryGrouper.group([], relativeTo: now, calendar: calendar).isEmpty)
    }

    @MainActor
    func testInMemoryStoreCRUD() throws {
        let store = InMemoryHistoryStore()
        try store.add(expression: "1+1", result: "2", mode: .basic)
        XCTAssertEqual(store.entries.count, 1)

        try store.add(expression: "2+2", result: "4", mode: .scientific)
        XCTAssertEqual(store.entries.count, 2)
        XCTAssertEqual(store.entries.first?.expression, "2+2")

        let id = try XCTUnwrap(store.entries.first?.id)
        try store.delete(id: id)
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertFalse(store.entries.contains { $0.id == id })

        try store.clearAll()
        XCTAssertTrue(store.entries.isEmpty)
    }
}
