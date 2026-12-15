import XCTest
@testable import CalculatorCore

final class CalculatorCoreSmokeTests: XCTestCase {
    func testLibraryExposesItsVersion() {
        XCTAssertEqual(CalculatorCoreInfo.version, "1.0.0")
    }
}
