import CalculatorCore
import SwiftUI

/// Root adaptive layout: compact phone UI with a History sheet, or the regular
/// iPad UI with a persistent collapsible History sidebar.
struct ContentView: View {
    let session: CalculatorSession
    let historyStore: any HistoryStoring

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("appearanceMode") private var appearanceRaw = AppearanceMode.system.rawValue
    @State private var showingHistory = false
    @State private var isSidebarVisible = true

    private var appearance: AppearanceMode {
        AppearanceMode(rawValue: appearanceRaw) ?? .system
    }

    private var theme: CalculatorTheme {
        CalculatorTheme(colorScheme: colorScheme)
    }

    var body: some View {
        GeometryReader { proxy in
            let layout = LayoutModeResolver.resolve(
                horizontalSizeClass: horizontalSizeClass,
                verticalSizeClass: verticalSizeClass,
                containerSize: proxy.size,
                mode: session.mode
            )
            content(for: layout, in: proxy.size)
                .background(theme.background)
                .preferredColorScheme(appearance.colorScheme)
        }
    }

    @ViewBuilder
    private func content(for layout: LayoutMode, in size: CGSize) -> some View {
        if layout == .regularBasic || layout == .regularScientific {
            HStack(spacing: 0) {
                if isSidebarVisible {
                    HistoryView(historyStore: historyStore, session: session, theme: theme)
                        .frame(width: min(340, max(280, size.width * 0.3)))
                        .background(theme.sidebarBackground)
                        .transition(.move(edge: .leading))
                }
                calculatorCanvas(for: layout)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .animation(.easeInOut(duration: 0.25), value: isSidebarVisible)
        } else {
            compactLayout(for: layout)
        }
    }

    private func compactLayout(for layout: LayoutMode) -> some View {
        VStack(spacing: 8) {
            topBar(opensHistorySheet: true)
            DisplayView(session: session, theme: theme)
                .frame(maxHeight: layout == .compactLandscapeScientific ? 90 : 150)
            keypad(for: layout)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .sheet(isPresented: $showingHistory) {
            HistoryView(
                historyStore: historyStore,
                session: session,
                theme: theme,
                dismissOnSelection: true,
                showsDoneButton: true
            )
            .presentationDetents([.medium, .large])
        }
    }

    private func calculatorCanvas(for layout: LayoutMode) -> some View {
        VStack(spacing: 8) {
            topBar(opensHistorySheet: false)
            DisplayView(session: session, theme: theme)
                .frame(maxHeight: 170)
            keypad(for: layout)
                .frame(maxWidth: layout == .regularBasic ? 420 : .infinity)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }

    private func topBar(opensHistorySheet: Bool) -> some View {
        HStack(spacing: 16) {
            Button {
                if opensHistorySheet {
                    showingHistory = true
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isSidebarVisible.toggle()
                    }
                }
            } label: {
                Image(systemName: opensHistorySheet ? "clock.arrow.circlepath" : "sidebar.left")
            }
            .accessibilityLabel(opensHistorySheet ? "History" : "Toggle history sidebar")

            Spacer()

            Text(session.mode == .basic ? "Basic" : "Scientific")
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.displaySecondaryText)

            Spacer()

            Menu {
                Picker("Appearance", selection: $appearanceRaw) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.label).tag(mode.rawValue)
                    }
                }
            } label: {
                Image(systemName: "paintbrush")
            }
            .accessibilityLabel("Appearance")
        }
        .font(.title3)
        .foregroundStyle(theme.displayPrimaryText)
        .padding(.top, 8)
    }

    @ViewBuilder
    private func keypad(for layout: LayoutMode) -> some View {
        switch layout {
        case .compactBasic, .regularBasic:
            BasicKeypadView(session: session, theme: theme, onModeToggle: toggleMode)
        case .compactPortraitScientific:
            ScientificKeypadView(session: session, theme: theme, compact: true, onModeToggle: toggleMode)
        case .compactLandscapeScientific, .regularScientific:
            ScientificKeypadView(session: session, theme: theme, compact: false, onModeToggle: toggleMode)
        }
    }

    private func toggleMode() {
        session.mode = session.mode == .basic ? .scientific : .basic
    }
}

private struct ContentPreview: View {
    @State private var session = CalculatorSession()
    @State private var history = InMemoryHistoryStore()

    var body: some View {
        ContentView(session: session, historyStore: history)
    }
}

#Preview("Calculator") {
    ContentPreview()
}

#Preview("Calculator Dark") {
    ContentPreview()
        .preferredColorScheme(.dark)
}
