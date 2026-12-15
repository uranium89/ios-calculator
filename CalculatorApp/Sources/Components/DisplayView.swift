import CalculatorCore
import SwiftUI
import UIKit

/// Expression line, live preview/result, status badges and clipboard actions.
struct DisplayView: View {
    let session: CalculatorSession
    let theme: CalculatorTheme

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack(spacing: 8) {
                Spacer(minLength: 0)
                if session.memoryValue != nil {
                    badge("M")
                }
                badge(session.angleUnit.label)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                Text(session.expressionText.isEmpty ? " " : session.expressionText)
                    .font(.system(size: 30, weight: .light, design: .rounded))
                    .foregroundStyle(theme.displayPrimaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .textSelection(.enabled)
            }
            .defaultScrollAnchor(.trailing)

            Text(displayText)
                .font(.system(size: 52, weight: .light, design: .rounded))
                .foregroundStyle(theme.displaySecondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .contentShape(Rectangle())
                .textSelection(.enabled)
                .gesture(swipeBackspace)
                .contextMenu { contextMenu }
                .accessibilityIdentifier("display-result")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private var displayText: String {
        session.previewResult ?? session.displayResult
    }

    private var swipeBackspace: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                if abs(value.translation.width) > 40, abs(value.translation.height) < 60 {
                    session.press(.backspace)
                }
            }
    }

    @ViewBuilder
    private var contextMenu: some View {
        Button("Copy Result") {
            UIPasteboard.general.string = displayText
        }
        Button("Copy Expression") {
            UIPasteboard.general.string = session.expressionText
        }
        Button("Paste") {
            if let text = UIPasteboard.general.string {
                session.paste(text)
            }
        }
    }

    private func badge(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(theme.displaySecondaryText)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(theme.displaySecondaryText.opacity(0.5), lineWidth: 1)
            )
    }
}

private struct DisplayPreview: View {
    @State private var session = CalculatorSession()
    let colorScheme: ColorScheme

    var body: some View {
        let theme = CalculatorTheme(colorScheme: colorScheme)
        DisplayView(session: session, theme: theme)
            .background(theme.background)
            .preferredColorScheme(colorScheme)
    }
}

#Preview("Display Dark") {
    DisplayPreview(colorScheme: .dark)
}

#Preview("Display Light") {
    DisplayPreview(colorScheme: .light)
}
