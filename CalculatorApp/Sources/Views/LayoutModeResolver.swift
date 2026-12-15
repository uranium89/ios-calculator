import CalculatorCore
import SwiftUI

/// Resolved keypad/layout configuration for the current window.
enum LayoutMode: Equatable {
    case compactBasic
    case compactPortraitScientific
    case compactLandscapeScientific
    case regularBasic
    case regularScientific
}

/// Pure mapping from size classes and container size to a layout mode.
/// Deliberately avoids `UIDevice` checks so iPad Split View / Slide Over
/// correctly falls back to the compact phone layout.
struct LayoutModeResolver {
    static func resolve(
        horizontalSizeClass: UserInterfaceSizeClass?,
        verticalSizeClass: UserInterfaceSizeClass?,
        containerSize: CGSize,
        mode: CalculatorMode
    ) -> LayoutMode {
        if horizontalSizeClass == .regular {
            return mode == .basic ? .regularBasic : .regularScientific
        }

        let isLandscape = verticalSizeClass == .compact
            || (verticalSizeClass == nil && containerSize.width > containerSize.height)
        if isLandscape {
            return .compactLandscapeScientific
        }

        return mode == .basic ? .compactBasic : .compactPortraitScientific
    }
}
