import CalculatorCore
import Foundation
import SwiftData
import SwiftUI

@main
struct CalculatorApp: App {
    @State private var session: CalculatorSession
    @State private var historyStore: SwiftDataHistoryStore?

    init() {
        let session = CalculatorSession()
        let store = Self.makeHistoryStore()
        if let store {
            session.onCalculationCommitted = { expression, result, mode in
                try? store.add(expression: expression, result: result, mode: mode)
            }
        }
        _session = State(initialValue: session)
        _historyStore = State(initialValue: store)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    /// Builds the on-device store, falling back to memory (and finally `nil`)
    /// so a corrupt store can never crash the app at launch. CloudKit sync is
    /// explicitly disabled: History stays local.
    private static func makeHistoryStore() -> SwiftDataHistoryStore? {
        let persistent = ModelConfiguration(cloudKitDatabase: .none)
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

struct ContentView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Calculator")
                .font(.largeTitle.bold())
            Text("Core v\(CalculatorCoreInfo.version)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView()
}
