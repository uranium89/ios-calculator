import Foundation

/// The unit used by trigonometric functions.
public enum AngleUnit: String, Codable, CaseIterable, Sendable {
    case degrees
    case radians

    /// Short label for the display, e.g. `DEG` / `RAD`.
    public var label: String {
        switch self {
        case .degrees:
            return "DEG"
        case .radians:
            return "RAD"
        }
    }
}
