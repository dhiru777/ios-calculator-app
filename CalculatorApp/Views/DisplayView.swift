import SwiftUI

struct DisplayView: View {
    let expressionText: String
    let displayText: String

    @State private var showCopied = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            // Expression line (e.g., "5 + 3 =")
            Text(expressionText.isEmpty ? " " : expressionText)
                .font(.system(size: 18, weight: .regular, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .trailing)

            // Main result line
            Text(displayText)
                .font(displayFont(for: displayText))
                .fontWeight(.light)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .frame(maxWidth: .infinity, alignment: .trailing)

            if showCopied {
                Text("Copied!")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onLongPressGesture {
            UIPasteboard.general.string = displayText
            withAnimation(.easeInOut(duration: 0.2)) {
                showCopied = true
            }
            // Hide "Copied!" after 1.5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showCopied = false
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Result: \(displayText). Long press to copy.")
    }

    private func displayFont(for text: String) -> Font {
        let length = text.count
        if length <= 9  { return .system(size: 72, weight: .light) }
        if length <= 13 { return .system(size: 54, weight: .light) }
        return .system(size: 38, weight: .light)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        DisplayView(expressionText: "5 + 3 =", displayText: "8")
    }
}
