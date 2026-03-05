import SwiftUI

// MARK: - Button Style Category

enum ButtonCategory {
    case digit
    case operation
    case utility
    case scientific
    case equals

    var backgroundColor: Color {
        switch self {
        case .digit:       return Color(.systemGray3)
        case .operation:   return .orange
        case .utility:     return Color(.systemGray2)
        case .scientific:  return Color(.systemGray5)
        case .equals:      return .orange
        }
    }

    var foregroundColor: Color {
        switch self {
        case .digit, .utility, .scientific: return Color(.label)
        case .operation, .equals:           return .white
        }
    }
}

// MARK: - CalcButtonView

struct CalcButtonView: View {
    let button: CalcButton
    let category: ButtonCategory
    /// Pass `true` for the "0" button which is double-wide in portrait
    var isWide: Bool = false
    var dynamicLabel: String? = nil   // allows overriding label (e.g., DEG/RAD)
    let action: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Button(action: action) {
            Text(dynamicLabel ?? button.displayLabel)
                .font(buttonFont)
                .fontWeight(.medium)
                .foregroundColor(category.foregroundColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(category.backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel(Text(dynamicLabel ?? button.displayLabel))
    }

    private var buttonFont: Font {
        // Scientific buttons need smaller text
        switch category {
        case .scientific: return .system(size: 16, weight: .regular, design: .monospaced)
        default:          return .system(size: 22, weight: .medium)
        }
    }
}

// MARK: - Scale Press Animation

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    HStack {
        CalcButtonView(button: .digit(7), category: .digit) {}
        CalcButtonView(button: .add, category: .operation) {}
        CalcButtonView(button: .equals, category: .equals) {}
    }
    .frame(height: 70)
    .padding()
    .background(Color.black)
}
