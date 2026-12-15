import XCTest

final class CalculatorAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Helpers

    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("-uiTesting")
        app.launch()
        return app
    }

    @MainActor
    private func tap(
        _ label: String,
        in app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let button = app.buttons[label]
        XCTAssertTrue(button.waitForExistence(timeout: 5), "Missing button \(label)", file: file, line: line)
        button.tap()
    }

    @MainActor
    private func displayValue(in app: XCUIApplication) -> String {
        let element = app.staticTexts["display-result"]
        XCTAssertTrue(element.waitForExistence(timeout: 5))
        return element.label
    }

    // MARK: - Tests

    @MainActor
    func testAppLaunches() throws {
        let app = launchApp()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
    }

    @MainActor
    func testBasicArithmetic() {
        let app = launchApp()
        tap("7", in: app)
        tap("multiply", in: app)
        tap("8", in: app)
        tap("equals", in: app)
        XCTAssertEqual(displayValue(in: app), "56")
    }

    @MainActor
    func testContextualPercent() {
        let app = launchApp()
        for label in ["1", "0", "0", "plus", "1", "0", "percent", "equals"] {
            tap(label, in: app)
        }
        XCTAssertEqual(displayValue(in: app), "110")
    }

    @MainActor
    func testScientificModeAndDegreeSine() {
        let app = launchApp()
        tap("show scientific keypad", in: app)
        tap("switch to degrees", in: app)
        tap("sine", in: app)
        tap("3", in: app)
        tap("0", in: app)
        tap("equals", in: app)
        XCTAssertEqual(displayValue(in: app), "0.5")
    }

    @MainActor
    func testHistoryRestoresCalculation() {
        let app = launchApp()
        tap("7", in: app)
        tap("multiply", in: app)
        tap("8", in: app)
        tap("equals", in: app)

        let entry = app.buttons.matching(identifier: "history-entry").firstMatch
        if !entry.waitForExistence(timeout: 2) {
            let historyToggle = app.buttons["history-toggle"]
            XCTAssertTrue(historyToggle.waitForExistence(timeout: 5))
            historyToggle.tap()
        }
        XCTAssertTrue(entry.waitForExistence(timeout: 5))
        entry.tap()

        let done = app.buttons["Done"]
        if done.waitForExistence(timeout: 1) {
            done.tap()
        }
        XCTAssertEqual(displayValue(in: app), "56")
    }
}
