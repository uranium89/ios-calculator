import CalculatorCore
import SwiftUI
import UIKit

/// Grouped, date-sectioned calculation History. Used both as a modal sheet on
/// compact widths and as the persistent sidebar on regular widths.
struct HistoryView: View {
    let historyStore: any HistoryStoring
    let session: CalculatorSession
    let theme: CalculatorTheme
    var dismissOnSelection: Bool = false
    var showsDoneButton: Bool = false

    @Environment(\.dismiss) private var dismiss
    @State private var showingClearConfirmation = false

    private var entries: [HistoryEntry] {
        historyStore.entries
    }

    private var sections: [HistorySection] {
        HistoryGrouper.group(entries)
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No History",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Your calculations will appear here.")
                    )
                } else {
                    List {
                        ForEach(sections) { section in
                            Section(section.bucket.rawValue) {
                                ForEach(section.entries) { entry in
                                    row(for: entry)
                                }
                                .onDelete { offsets in
                                    delete(offsets, in: section)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(theme.background)
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Clear", role: .destructive) {
                        showingClearConfirmation = true
                    }
                    .disabled(entries.isEmpty)
                }
                if showsDoneButton {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
            }
            .confirmationDialog(
                "Clear all history?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    try? historyStore.clearAll()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func row(for entry: HistoryEntry) -> some View {
        Button {
            session.restore(expression: entry.expression, result: entry.result, asExpression: true)
            if dismissOnSelection {
                dismiss()
            }
        } label: {
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 6) {
                    if entry.mode == .scientific {
                        modeBadge("Scientific")
                    }
                    Text(entry.expression)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Text("= \(entry.result)")
                    .font(.title3.weight(.semibold))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("history-entry")
        .contextMenu {
            Button("Load Expression") {
                session.restore(expression: entry.expression, result: entry.result, asExpression: true)
            }
            Button("Load Result") {
                session.restore(expression: entry.expression, result: entry.result, asExpression: false)
            }
            Button("Copy Expression") {
                UIPasteboard.general.string = entry.expression
            }
            Button("Copy Result") {
                UIPasteboard.general.string = entry.result
            }
            Button("Delete", role: .destructive) {
                try? historyStore.delete(id: entry.id)
            }
        }
    }

    private func modeBadge(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(theme.displaySecondaryText)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(theme.scientificButtonBackground, in: Capsule())
    }

    private func delete(_ offsets: IndexSet, in section: HistorySection) {
        for index in offsets where section.entries.indices.contains(index) {
            try? historyStore.delete(id: section.entries[index].id)
        }
    }
}

private struct HistoryPreview: View {
    @State private var session = CalculatorSession()
    @State private var history = InMemoryHistoryStore(entries: [
        HistoryEntry(expression: "100 + 10%", result: "110", mode: .basic),
        HistoryEntry(expression: "sin(30)", result: "0.5", mode: .scientific),
        HistoryEntry(
            expression: "12 × 12",
            result: "144",
            mode: .basic,
            createdAt: Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now
        ),
        HistoryEntry(
            expression: "2 + 2",
            result: "4",
            mode: .basic,
            createdAt: Calendar.current.date(byAdding: .day, value: -20, to: .now) ?? .now
        )
    ])
    let colorScheme: ColorScheme

    var body: some View {
        HistoryView(
            historyStore: history,
            session: session,
            theme: CalculatorTheme(colorScheme: colorScheme),
            showsDoneButton: true
        )
        .preferredColorScheme(colorScheme)
    }
}

#Preview("History Dark") {
    HistoryPreview(colorScheme: .dark)
}

#Preview("History Light") {
    HistoryPreview(colorScheme: .light)
}
