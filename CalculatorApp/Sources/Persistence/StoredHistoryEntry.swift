import CalculatorCore
import Foundation
import SwiftData

/// SwiftData mirror of ``HistoryEntry``. Persistence lives only in the app
/// target; CalculatorCore stays free of SwiftData.
@Model
final class StoredHistoryEntry {
    @Attribute(.unique) var id: UUID
    var expression: String
    var result: String
    var modeRaw: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        expression: String,
        result: String,
        mode: CalculatorMode,
        createdAt: Date = .now
    ) {
        self.id = id
        self.expression = expression
        self.result = result
        self.modeRaw = mode.rawValue
        self.createdAt = createdAt
    }

    var mode: CalculatorMode {
        CalculatorMode(rawValue: modeRaw) ?? .basic
    }

    func toDomainEntry() -> HistoryEntry {
        HistoryEntry(
            id: id,
            expression: expression,
            result: result,
            mode: mode,
            createdAt: createdAt
        )
    }
}
