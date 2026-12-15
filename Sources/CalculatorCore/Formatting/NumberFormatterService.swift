import Foundation

/// Formats ``CalcValue`` results for the calculator display: grouping
/// separators, trimmed trailing zeros and scientific notation outside the
/// configured magnitude window.
public struct NumberFormatterService: Sendable {
    /// Maximum number of digits after the decimal separator.
    public let maximumFractionDigits: Int
    /// Magnitude at or above which scientific notation is used.
    public let scientificUpperThreshold: Double
    /// Non-zero magnitude below which scientific notation is used.
    public let scientificLowerThreshold: Double

    public init(
        maximumFractionDigits: Int = 12,
        scientificUpperThreshold: Double = 1e9,
        scientificLowerThreshold: Double = 1e-9
    ) {
        self.maximumFractionDigits = maximumFractionDigits
        self.scientificUpperThreshold = scientificUpperThreshold
        self.scientificLowerThreshold = scientificLowerThreshold
    }

    public func string(from value: CalcValue) -> String {
        switch value {
        case .decimal(let decimal):
            return string(from: decimal)
        case .double(let double):
            return string(from: double)
        }
    }

    public func string(from decimal: Decimal) -> String {
        let double = NSDecimalNumber(decimal: decimal).doubleValue
        if decimal != 0, shouldUseScientific(double) {
            return scientificString(double)
        }
        return groupedString(decimal: decimal)
    }

    public func string(from double: Double) -> String {
        guard double.isFinite else { return "Error" }
        if double == 0 { return "0" }
        if shouldUseScientific(double) {
            return scientificString(double)
        }
        return groupedString(double: double)
    }

    // MARK: - Plain decimals

    private func groupedString(decimal: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.decimalSeparator = "."
        formatter.maximumFractionDigits = maximumFractionDigits
        formatter.minimumFractionDigits = 0
        formatter.roundingMode = .halfUp
        return formatter.string(from: NSDecimalNumber(decimal: decimal)) ?? "0"
    }

    private func groupedString(double: Double) -> String {
        var text = String(
            format: "%.\(maximumFractionDigits)f",
            locale: Locale(identifier: "en_US_POSIX"),
            double
        )
        if text.contains(".") {
            while text.hasSuffix("0") {
                text.removeLast()
            }
            if text.hasSuffix(".") {
                text.removeLast()
            }
        }
        if text == "-0" {
            text = "0"
        }
        return groupingIntegerPart(of: text)
    }

    private func groupingIntegerPart(of text: String) -> String {
        var sign = ""
        var body = text
        if body.hasPrefix("-") {
            sign = "-"
            body.removeFirst()
        }
        let parts = body.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        var integer = String(parts[0])
        let fraction = parts.count > 1 ? "." + parts[1] : ""
        var grouped = ""
        while integer.count > 3 {
            grouped = "," + integer.suffix(3) + grouped
            integer.removeLast(3)
        }
        return sign + integer + grouped + fraction
    }

    // MARK: - Scientific notation

    private func shouldUseScientific(_ value: Double) -> Bool {
        let magnitude = abs(value)
        guard magnitude != 0 else { return false }
        return magnitude >= scientificUpperThreshold || magnitude < scientificLowerThreshold
    }

    private func scientificString(_ value: Double) -> String {
        let text = String(format: "%.8e", locale: Locale(identifier: "en_US_POSIX"), value).lowercased()
        let parts = text.split(separator: "e")
        var mantissa = String(parts[0])
        if mantissa.contains(".") {
            while mantissa.hasSuffix("0") {
                mantissa.removeLast()
            }
            if mantissa.hasSuffix(".") {
                mantissa.removeLast()
            }
        }
        let exponent = parts.count > 1 ? (Int(parts[1]) ?? 0) : 0
        return "\(mantissa)e\(exponent)"
    }
}
