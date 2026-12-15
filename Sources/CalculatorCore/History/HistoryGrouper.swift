import Foundation

/// Date bucket used by the grouped History list.
public enum HistoryBucket: String, CaseIterable, Hashable, Sendable {
    case today = "Today"
    case previousSevenDays = "Previous 7 Days"
    case earlier = "Earlier"
}

/// One section of the grouped History list.
public struct HistorySection: Identifiable, Equatable, Sendable {
    public let bucket: HistoryBucket
    public let entries: [HistoryEntry]

    public var id: HistoryBucket { bucket }

    public init(bucket: HistoryBucket, entries: [HistoryEntry]) {
        self.bucket = bucket
        self.entries = entries
    }
}

/// Groups History entries by date, newest first, omitting empty buckets.
public struct HistoryGrouper: Sendable {
    public init() {}

    public static func group(
        _ entries: [HistoryEntry],
        relativeTo now: Date = .now,
        calendar: Calendar = .current
    ) -> [HistorySection] {
        let sorted = entries.sorted { $0.createdAt > $1.createdAt }
        var buckets: [HistoryBucket: [HistoryEntry]] = [:]
        for entry in sorted {
            buckets[bucket(for: entry.createdAt, relativeTo: now, calendar: calendar), default: []].append(entry)
        }
        return HistoryBucket.allCases.compactMap { bucket in
            guard let entries = buckets[bucket], !entries.isEmpty else { return nil }
            return HistorySection(bucket: bucket, entries: entries)
        }
    }

    /// Classifies a date as today, within the previous seven days, or earlier.
    public static func bucket(
        for date: Date,
        relativeTo now: Date,
        calendar: Calendar = .current
    ) -> HistoryBucket {
        if calendar.isDate(date, inSameDayAs: now) {
            return .today
        }
        guard let sevenDaysAgo = calendar.date(
            byAdding: .day,
            value: -7,
            to: calendar.startOfDay(for: now)
        ) else {
            return .earlier
        }
        return date >= sevenDaysAgo ? .previousSevenDays : .earlier
    }
}
