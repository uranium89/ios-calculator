import Foundation

/// A calculator value that keeps exact base-10 arithmetic in `Decimal`
/// whenever possible and falls back to `Double` for transcendental results.
public enum CalcValue: Equatable, Sendable {
    case decimal(Decimal)
    case double(Double)

    /// The value represented as a `Double`.
    public var asDouble: Double {
        switch self {
        case .decimal(let value):
            return NSDecimalNumber(decimal: value).doubleValue
        case .double(let value):
            return value
        }
    }

    /// The value as an exact `Decimal`, when it has one.
    public var asDecimalIfExact: Decimal? {
        switch self {
        case .decimal(let value):
            return value
        case .double(let value):
            guard value.isFinite else { return nil }
            let decimal = Decimal(value)
            guard NSDecimalNumber(decimal: decimal).doubleValue == value else { return nil }
            return decimal
        }
    }

    /// Whether the value is exactly zero.
    public var isZero: Bool {
        switch self {
        case .decimal(let value):
            return value == 0
        case .double(let value):
            return value == 0
        }
    }

    /// Returns the value with `-0` collapsed to `0`, or `nil` for
    /// `NaN`/infinite values that cannot be displayed.
    public func normalized() -> CalcValue? {
        switch self {
        case .decimal(let value):
            guard !value.isNaN else { return nil }
            return value == 0 ? .decimal(0) : .decimal(value)
        case .double(let value):
            guard value.isFinite else { return nil }
            return value == 0 ? .decimal(0) : .double(value)
        }
    }

    /// Wraps a `Double` result, keeping exact integers as `Decimal`.
    public static func fromDouble(_ value: Double) -> CalcValue? {
        guard value.isFinite else { return nil }
        if value == 0 { return .decimal(0) }
        if value == value.rounded(), abs(value) < 1e15 {
            return .decimal(Decimal(value))
        }
        return .double(value)
    }
}
