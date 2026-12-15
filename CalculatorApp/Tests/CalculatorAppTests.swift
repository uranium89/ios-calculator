import CalculatorCore
import XCTest
@testable import CalculatorApp

final class CalculatorAppTests: XCTestCase {
    @MainActor
    func testContentViewCanBeConstructed() {
        let view = ContentView(
            session: CalculatorSession(),
            historyStore: InMemoryHistoryStore()
        )
        XCTAssertNotNil(view)
    }
}
