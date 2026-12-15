import CalculatorCore
import SwiftUI
import XCTest
@testable import CalculatorApp

final class AdaptiveLayoutSelectionTests: XCTestCase {
    private let portrait = CGSize(width: 390, height: 844)
    private let landscape = CGSize(width: 844, height: 390)
    private let iPad = CGSize(width: 1024, height: 1366)

    func testCompactPortraitUsesMode() {
        XCTAssertEqual(resolve(.compact, .regular, portrait, .basic), .compactBasic)
        XCTAssertEqual(resolve(.compact, .regular, portrait, .scientific), .compactPortraitScientific)
    }

    func testCompactLandscapeForcesScientific() {
        XCTAssertEqual(resolve(.compact, .compact, landscape, .basic), .compactLandscapeScientific)
        XCTAssertEqual(resolve(.compact, .compact, landscape, .scientific), .compactLandscapeScientific)
    }

    func testLandscapeInferredFromContainerWhenSizeClassUnavailable() {
        XCTAssertEqual(resolve(nil, nil, landscape, .basic), .compactLandscapeScientific)
        XCTAssertEqual(resolve(nil, nil, portrait, .basic), .compactBasic)
    }

    func testRegularWidthUsesSidebarLayouts() {
        XCTAssertEqual(resolve(.regular, .regular, iPad, .basic), .regularBasic)
        XCTAssertEqual(resolve(.regular, .regular, iPad, .scientific), .regularScientific)
    }

    private func resolve(
        _ horizontal: UserInterfaceSizeClass?,
        _ vertical: UserInterfaceSizeClass?,
        _ size: CGSize,
        _ mode: CalculatorMode
    ) -> LayoutMode {
        LayoutModeResolver.resolve(
            horizontalSizeClass: horizontal,
            verticalSizeClass: vertical,
            containerSize: size,
            mode: mode
        )
    }
}
