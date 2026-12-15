import CalculatorCore
import Foundation
import SwiftData
import SwiftUI

@main
struct CalculatorApp: App {
    @State private var session: CalculatorSession
    private let history: any HistoryStoring

    init() {
        let session = CalculatorSession()
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")
        let store = isUITesting ? nil : Self.makeHistoryStore()

        let history: any HistoryStoring
        if let store {
            history = store
        } else {
            history = InMemoryHistoryStore()
        }

        session.onCalculationCommitted = { expression, result, mode in
            try? history.add(expression: expression, result: result, mode: mode)
        }

        _session = State(initialValue: session)
        self.history = history
    }

    var body: some Scene {
        WindowGroup {
            ContentView(session: session, historyStore: history)
        }
        .commands {
            CommandMenu("Calculator") {
                Button("Basic Mode") {
                    session.mode = .basic
                }
                .keyboardShortcut("1", modifiers: .command)

                Button("Scientific Mode") {
                    session.mode = .scientific
                }
                .keyboardShortcut("2", modifiers: .command)
            }
        }
    }

    /// Builds the on-device store, falling back to memory (and finally to an
    /// in-memory History store in `init`) so a corrupt store can never crash
    /// the app at launch. CloudKit sync is explicitly disabled.
    private static func makeHistoryStore() -> SwiftDataHistoryStore? {
        let supportDirectory = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)
        let storeURL = supportDirectory.appending(path: "CalculatorHistory.store")
        let persistent = ModelConfiguration(url: storeURL, cloudKitDatabase: .none)
        if let container = try? ModelContainer(for: StoredHistoryEntry.self, configurations: persistent) {
            return SwiftDataHistoryStore(modelContext: container.mainContext)
        }
        let inMemory = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        if let container = try? ModelContainer(for: StoredHistoryEntry.self, configurations: inMemory) {
            return SwiftDataHistoryStore(modelContext: container.mainContext)
        }
        return nil
    }
}
