import Foundation

/// A completed calculation shown in History.
public struct HistoryEntry: Identifiable, Equatable, Codable, Sendable {
    public let id: UUID
    public let expression: String
    public let result: String
    public let mode: CalculatorMode
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        expression: String,
        result: String,
        mode: CalculatorMode,
        createdAt: Date = .now
    ) {
        self.id = id
        self.expression = expression
        self.result = result
        self.mode = mode
        self.createdAt = createdAt
    }
}
