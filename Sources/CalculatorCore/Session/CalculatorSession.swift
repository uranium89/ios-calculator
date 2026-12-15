import Foundation
import Observation

/// Stateful calculator orchestrator: turns key presses into expression text,
/// live previews, committed results and memory-register updates.
///
/// The session is `@MainActor` so every state transition is unit-testable
/// without SwiftUI; views only dispatch ``CalculatorKey`` intents.
@MainActor
@Observable
public final class CalculatorSession {
    // MARK: - Observable state

    /// The expression currently being edited.
    public private(set) var expressionText: String = ""
    /// The primary display value: live result while editing, committed result after `=`.
    public private(set) var displayResult: String = "0"
    /// Live evaluated result while the expression is still being typed.
    public private(set) var previewResult: String?
    /// Whether the display currently shows a committed `=` result.
    public private(set) var hasCommittedResult = false
    /// Whether the last evaluation failed.
    public private(set) var isError = false
    /// Active keypad configuration.
    public var mode: CalculatorMode = .basic
    /// Unit used by trigonometric functions.
    public private(set) var angleUnit: AngleUnit = .radians
    /// Whether the `2nd` alternate function labels are active.
    public private(set) var isSecondActive = false
    /// Single in-session memory register.
    public private(set) var memoryValue: CalcValue?
    /// The operator key that is currently pending, for UI highlighting.
    public private(set) var activeOperatorHighlight: CalculatorKey?

    /// Fired after a successful `=` with the source expression, formatted
    /// result and current mode.
    public var onCalculationCommitted: ((_ expression: String, _ result: String, _ mode: CalculatorMode) -> Void)?

    // MARK: - Private state

    private let evaluator = ExpressionEvaluator()
    private let formatter = NumberFormatterService()
    private var committedRawResult: String?
    private var lastBinaryOperation: (symbol: String, operand: String)?

    private static let functionSuffixes = [
        "reciprocal(", "asinh(", "acosh(", "atanh(", "sinh(", "cosh(", "tanh(",
        "asin(", "acos(", "atan(", "log10(", "log2(", "tenpow(", "twopow(",
        "sin(", "cos(", "tan(", "exp(", "ln(", "√(", "∛("
    ].sorted { $0.count > $1.count }

    public init() {}

    // MARK: - Intent handling

    /// Handles a single key press.
    public func press(_ key: CalculatorKey) {
        switch key {
        case .digit(let value):
            guard (0...9).contains(value) else { return }
            appendDigit(String(value))
        case .decimalPoint:
            appendDecimalPoint()
        case .add:
            appendOperator("+")
            activeOperatorHighlight = .add
        case .subtract:
            appendOperator("−")
            activeOperatorHighlight = .subtract
        case .multiply:
            appendOperator("×")
            activeOperatorHighlight = .multiply
        case .divide:
            appendOperator("÷")
            activeOperatorHighlight = .divide
        case .xPowerY:
            appendOperator("^")
            activeOperatorHighlight = .xPowerY
        case .yRootX:
            appendOperator("yroot")
            activeOperatorHighlight = .yRootX
        case .logBaseY:
            appendOperator("logbase")
            activeOperatorHighlight = .logBaseY
        case .ee:
            appendOperator("ee")
            activeOperatorHighlight = .ee
        case .equals:
            commit()
            activeOperatorHighlight = nil
            return
        case .percent:
            appendPostfix("%")
        case .factorial:
            appendPostfix("!")
        case .xSquared:
            appendPostfix("²")
        case .xCubed:
            appendPostfix("³")
        case .toggleSign:
            toggleSign()
        case .allClear:
            clearAll()
        case .clearEntry:
            clearEntry()
        case .backspace:
            backspace()
        case .leftParen:
            appendLeftParen()
        case .rightParen:
            appendRightParen()
        case .mc:
            memoryValue = nil
        case .mPlus:
            updateMemory(adding: true)
        case .mMinus:
            updateMemory(adding: false)
        case .mr:
            recallMemory()
        case .secondFunction:
            isSecondActive.toggle()
        case .toggleAngleUnit:
            angleUnit = angleUnit == .degrees ? .radians : .degrees
        case .sin:
            appendFunction(isSecondActive ? "asin(" : "sin(")
        case .cos:
            appendFunction(isSecondActive ? "acos(" : "cos(")
        case .tan:
            appendFunction(isSecondActive ? "atan(" : "tan(")
        case .asin:
            appendFunction("asin(")
        case .acos:
            appendFunction("acos(")
        case .atan:
            appendFunction("atan(")
        case .sinh:
            appendFunction(isSecondActive ? "asinh(" : "sinh(")
        case .cosh:
            appendFunction(isSecondActive ? "acosh(" : "cosh(")
        case .tanh:
            appendFunction(isSecondActive ? "atanh(" : "tanh(")
        case .asinh:
            appendFunction("asinh(")
        case .acosh:
            appendFunction("acosh(")
        case .atanh:
            appendFunction("atanh(")
        case .ln:
            appendFunction("ln(")
        case .log10:
            appendFunction("log10(")
        case .log2:
            appendFunction("log2(")
        case .ePowerX:
            appendFunction("exp(")
        case .tenPowerX:
            appendFunction("tenpow(")
        case .twoPowerX:
            appendFunction("twopow(")
        case .reciprocal:
            appendFunction("reciprocal(")
        case .sqrt:
            appendFunction("√(")
        case .cbrt:
            appendFunction("∛(")
        case .pi:
            appendOperandText("π")
        case .e:
            appendOperandText("e")
        case .random:
            appendOperandText(formatter.string(from: CalcValue.double(Double.random(in: 0..<1))))
        }
        refresh()
    }

    // MARK: - Clipboard / history

    /// Pastes calculator text after stripping unsupported characters.
    /// Strings longer than 500 characters are rejected.
    public func paste(_ text: String) {
        guard text.count <= 500 else { return }
        let allowed = CharacterSet(charactersIn: "0123456789.+-−×÷*/^()%! ²³√∛πeabcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")
        let sanitized = String(text.filter { character in
            character.unicodeScalars.allSatisfy { allowed.contains($0) }
        })
        let trimmed = sanitized.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, (try? ExpressionTokenizer().tokenize(trimmed)) != nil else { return }
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        expressionText.append(contentsOf: trimmed)
        refresh()
    }

    /// Restores a history entry either as an editable expression or as a
    /// committed result.
    public func restore(expression: String, result: String?, asExpression: Bool) {
        isError = false
        if asExpression {
            expressionText = expression
            hasCommittedResult = false
            committedRawResult = nil
            lastBinaryOperation = nil
            displayResult = result ?? "0"
            refresh()
        } else {
            let value = (result ?? expression).replacingOccurrences(of: ",", with: "")
            expressionText = ""
            displayResult = result ?? expression
            committedRawResult = value
            hasCommittedResult = true
            previewResult = nil
            lastBinaryOperation = nil
        }
    }

    // MARK: - Entry

    private func appendDigit(_ digit: String) {
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        if let last = expressionText.last, last == "0" {
            let before = expressionText.dropLast().last
            if before == nil || isOperatorOrOpenParen(before!) {
                expressionText.removeLast()
            }
        }
        expressionText.append(digit)
    }

    private func appendDecimalPoint() {
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        if trailingOperandText().contains(".") {
            return
        }
        if let last = expressionText.last, last == ")" || "%!²³".contains(last) {
            expressionText.append("×0.")
            return
        }
        if expressionText.isEmpty || expressionText.hasSuffix("(") {
            expressionText.append("0")
        } else if let last = expressionText.last, isBinaryOperator(last) {
            expressionText.append("0")
        }
        expressionText.append(".")
    }

    private func appendOperator(_ symbol: String) {
        if isError {
            clearAll()
        }
        if hasCommittedResult {
            expressionText = (committedRawResult ?? "0") + symbol
            hasCommittedResult = false
            committedRawResult = nil
            return
        }
        if expressionText.isEmpty {
            expressionText = "0" + symbol
            return
        }
        if expressionText.hasSuffix("(") {
            return
        }
        if let last = expressionText.last, isBinaryOperator(last) {
            expressionText.removeLast()
            expressionText.append(contentsOf: symbol)
            return
        }
        if expressionText.hasSuffix(".") {
            expressionText.removeLast()
        }
        expressionText.append(contentsOf: symbol)
    }

    private func appendPostfix(_ symbol: String) {
        if hasCommittedResult {
            guard let raw = committedRawResult else { return }
            expressionText = raw
            hasCommittedResult = false
            committedRawResult = nil
        } else if isError {
            resetForNewEntry()
            return
        }
        guard let last = expressionText.last,
              last.isNumber || last == ")" || last == "π" || last == "e" || last == "." || "²³!%".contains(last) else {
            return
        }
        expressionText.append(contentsOf: symbol)
    }

    private func appendLeftParen() {
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        expressionText.append("(")
    }

    private func appendRightParen() {
        guard !expressionText.isEmpty else { return }
        let balance = expressionText.reduce(0) { partial, character in
            if character == "(" { return partial + 1 }
            if character == ")" { return partial - 1 }
            return partial
        }
        guard balance > 0 else { return }
        if let last = expressionText.last, isBinaryOperator(last) || last == "(" {
            return
        }
        expressionText.append(")")
    }

    private func appendFunction(_ text: String) {
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        expressionText.append(contentsOf: text)
    }

    private func appendOperandText(_ text: String) {
        if hasCommittedResult || isError {
            resetForNewEntry()
        }
        if let last = expressionText.last,
           let first = text.first,
           endsValue(last),
           startsValue(first) {
            expressionText.append("×")
        }
        expressionText.append(contentsOf: text)
    }

    // MARK: - Commands

    private func commit() {
        if hasCommittedResult {
            repeatLastOperation()
            return
        }
        guard !expressionText.isEmpty else { return }

        let source = expressionText
        switch evaluator.evaluate(source, angleUnit: angleUnit, allowAutoClose: true) {
        case .success(let value):
            let formatted = formatter.string(from: value)
            expressionText = ""
            displayResult = formatted
            previewResult = nil
            hasCommittedResult = true
            isError = false
            committedRawResult = rawString(for: value)
            lastBinaryOperation = extractLastOperation(from: source)
            onCalculationCommitted?(source, formatted, mode)
        case .failure:
            displayResult = "Error"
            previewResult = nil
            isError = true
        }
    }

    private func repeatLastOperation() {
        guard let operation = lastBinaryOperation, let raw = committedRawResult else { return }
        expressionText = raw + operation.symbol + operation.operand
        hasCommittedResult = false
        committedRawResult = nil
        commit()
    }

    private func toggleSign() {
        if hasCommittedResult, let raw = committedRawResult {
            let toggled = raw.hasPrefix("-") ? String(raw.dropFirst()) : "-" + raw
            if case .success(let value) = evaluator.evaluate(toggled, angleUnit: angleUnit) {
                committedRawResult = rawString(for: value)
                displayResult = formatter.string(from: value)
            }
            return
        }

        var start = expressionText.endIndex
        while start > expressionText.startIndex {
            let previous = expressionText.index(before: start)
            let character = expressionText[previous]
            guard character.isNumber || character == "." else { break }
            start = previous
        }

        guard start < expressionText.endIndex else {
            if expressionText.isEmpty {
                expressionText = "−"
            }
            return
        }

        var signedStart = start
        if start > expressionText.startIndex {
            let minusIndex = expressionText.index(before: start)
            if expressionText[minusIndex] == "-" || expressionText[minusIndex] == "−" {
                let beforeMinus = minusIndex > expressionText.startIndex
                    ? expressionText[expressionText.index(before: minusIndex)]
                    : nil
                if beforeMinus == nil || isBinaryOperator(beforeMinus!) || beforeMinus == "(" {
                    signedStart = minusIndex
                }
            }
        }

        if signedStart < start {
            expressionText.remove(at: signedStart)
        } else {
            expressionText.insert("−", at: start)
        }
    }

    private func clearAll() {
        expressionText = ""
        displayResult = "0"
        previewResult = nil
        hasCommittedResult = false
        committedRawResult = nil
        lastBinaryOperation = nil
        isError = false
        activeOperatorHighlight = nil
    }

    private func clearEntry() {
        if hasCommittedResult || isError {
            clearAll()
            return
        }
        while let last = expressionText.last, last.isNumber || last == "." {
            expressionText.removeLast()
        }
        if expressionText.isEmpty {
            displayResult = "0"
            previewResult = nil
        }
    }

    private func backspace() {
        if hasCommittedResult {
            expressionText = committedRawResult ?? ""
            hasCommittedResult = false
            committedRawResult = nil
        }
        if isError {
            isError = false
            displayResult = "0"
        }
        for suffix in Self.functionSuffixes where expressionText.hasSuffix(suffix) {
            expressionText.removeLast(suffix.count)
            return
        }
        if !expressionText.isEmpty {
            expressionText.removeLast()
        }
    }

    // MARK: - Memory

    private func updateMemory(adding: Bool) {
        guard let current = currentValue?.normalized() else { return }
        let currentRaw = rawString(for: current)
        let memoryRaw = memoryValue.map { rawString(for: $0) } ?? "0"
        let expression = "(\(memoryRaw)) \(adding ? "+" : "−") (\(currentRaw))"
        if case .success(let value) = evaluator.evaluate(expression, angleUnit: angleUnit) {
            memoryValue = value
        }
    }

    private func recallMemory() {
        guard let memoryValue else { return }
        appendOperandText(rawString(for: memoryValue))
    }

    // MARK: - Derived state

    private var currentValue: CalcValue? {
        if hasCommittedResult, let raw = committedRawResult {
            return try? evaluator.evaluate(raw, angleUnit: angleUnit).get()
        }
        guard !expressionText.isEmpty else { return nil }
        return try? evaluator.evaluate(expressionText, angleUnit: angleUnit, allowAutoClose: true).get()
    }

    private func refresh() {
        if hasCommittedResult || isError {
            previewResult = nil
            return
        }
        guard !expressionText.isEmpty else {
            previewResult = nil
            displayResult = "0"
            return
        }
        switch evaluator.evaluate(expressionText, angleUnit: angleUnit, allowAutoClose: true) {
        case .success(let value):
            let formatted = formatter.string(from: value)
            previewResult = formatted
            displayResult = formatted
        case .failure:
            previewResult = nil
            let operand = trailingOperandText()
            if !operand.isEmpty {
                displayResult = operand
            }
        }
    }

    private func resetForNewEntry() {
        expressionText = ""
        displayResult = "0"
        previewResult = nil
        hasCommittedResult = false
        committedRawResult = nil
        lastBinaryOperation = nil
        isError = false
        activeOperatorHighlight = nil
    }

    private func trailingOperandText() -> String {
        var result = ""
        for character in expressionText.reversed() {
            if character.isNumber || character == "." {
                result = String(character) + result
            } else {
                break
            }
        }
        return result
    }

    private func rawString(for value: CalcValue) -> String {
        switch value {
        case .decimal(let decimal):
            return NSDecimalNumber(decimal: decimal).stringValue
        case .double(let double):
            return String(double)
        }
    }

    private func extractLastOperation(from expression: String) -> (symbol: String, operand: String)? {
        var depth = 0
        var index = expression.endIndex
        while index > expression.startIndex {
            let previous = expression.index(before: index)
            let character = expression[previous]

            if character == ")" {
                depth += 1
            } else if character == "(" {
                depth -= 1
            } else if depth == 0 {
                for word in ["yroot", "logbase", "ee"] where expression[..<index].hasSuffix(word) {
                    let operand = String(expression[index...])
                    if !operand.isEmpty {
                        return (word, operand)
                    }
                }
                if "+−-×*/÷^".contains(character) {
                    let before = previous > expression.startIndex
                        ? expression[expression.index(before: previous)]
                        : nil
                    let isUnary = before.map { "+−-×*/÷^(".contains($0) } ?? true
                    if !isUnary {
                        let operand = String(expression[index...])
                        if !operand.isEmpty {
                            return (String(character), operand)
                        }
                    }
                }
            }
            index = previous
        }
        return nil
    }

    // MARK: - Character helpers

    private func isBinaryOperator(_ character: Character) -> Bool {
        "+−-×*/÷^".contains(character)
    }

    private func isOperatorOrOpenParen(_ character: Character) -> Bool {
        isBinaryOperator(character) || character == "("
    }

    private func endsValue(_ character: Character) -> Bool {
        character.isNumber || character == "." || character == ")" || character == "π" || character == "e" || "%!²³".contains(character)
    }

    private func startsValue(_ character: Character) -> Bool {
        character.isNumber || character == "." || character == "π" || character == "e"
    }
}
