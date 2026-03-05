import SwiftUI

struct BasicKeypadView: View {
    @ObservedObject var vm: CalculatorViewModel

    // Standard iOS calculator layout
    private let rows: [[CalcButton]] = [
        [.clear, .negate, .percent, .divide],
        [.digit(7), .digit(8), .digit(9), .multiply],
        [.digit(4), .digit(5), .digit(6), .subtract],
        [.digit(1), .digit(2), .digit(3), .add],
        [.digit(0), .decimal, .equals]
    ]

    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 10
            let cols = 4
            let buttonWidth = (geo.size.width - spacing * CGFloat(cols - 1)) / CGFloat(cols)
            let buttonHeight = buttonWidth   // square buttons

            VStack(spacing: spacing) {
                ForEach(rows.indices, id: \.self) { rowIdx in
                    HStack(spacing: spacing) {
                        let row = rows[rowIdx]
                        ForEach(row.indices, id: \.self) { colIdx in
                            let button = row[colIdx]
                            if button == .digit(0) {
                                // "0" is double-wide in the last row
                                CalcButtonView(
                                    button: button,
                                    category: category(for: button),
                                    isWide: true
                                ) { vm.tap(button) }
                                .frame(width: buttonWidth * 2 + spacing, height: buttonHeight)
                            } else if rowIdx == rows.count - 1 && colIdx == 0 {
                                // Already handled above — skip duplicate render
                                EmptyView()
                            } else {
                                CalcButtonView(
                                    button: button,
                                    category: category(for: button)
                                ) { vm.tap(button) }
                                .frame(width: buttonWidth, height: buttonHeight)
                            }
                        }
                    }
                }
            }
        }
    }

    private func category(for button: CalcButton) -> ButtonCategory {
        switch button {
        case .clear, .negate, .percent:    return .utility
        case .add, .subtract, .multiply,
             .divide, .power:             return .operation
        case .equals:                     return .equals
        default:                          return .digit
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        BasicKeypadView(vm: CalculatorViewModel())
            .padding()
    }
}
