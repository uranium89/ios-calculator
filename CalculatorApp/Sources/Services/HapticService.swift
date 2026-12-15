import CalculatorCore
import UIKit

/// Haptic feedback boundary, injectable for previews and tests.
@MainActor
protocol HapticFeedbackProviding: AnyObject {
    var isEnabled: Bool { get set }
    func prepare()
    func impact(for key: CalculatorKey)
    func error()
}

/// iPhone haptics: light taps for digits/functions, medium for operators and
/// `=`, and an error notification when evaluation fails. No-ops on hardware
/// without haptics (iPad) or when the user disables them.
@MainActor
final class HapticService: HapticFeedbackProviding {
    var isEnabled: Bool

    private let supportsHaptics: Bool
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let notification = UINotificationFeedbackGenerator()

    init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
        self.supportsHaptics = UIDevice.current.userInterfaceIdiom == .phone
    }

    func prepare() {
        guard isEnabled, supportsHaptics else { return }
        lightImpact.prepare()
        mediumImpact.prepare()
        notification.prepare()
    }

    func impact(for key: CalculatorKey) {
        guard isEnabled, supportsHaptics else { return }
        switch key {
        case .add, .subtract, .multiply, .divide, .equals, .xPowerY, .yRootX, .logBaseY, .ee:
            mediumImpact.impactOccurred()
        default:
            lightImpact.impactOccurred()
        }
    }

    func error() {
        guard isEnabled, supportsHaptics else { return }
        notification.notificationOccurred(.error)
    }
}
