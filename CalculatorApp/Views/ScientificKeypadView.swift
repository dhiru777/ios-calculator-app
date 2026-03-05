import SwiftUI

struct ScientificKeypadView: View {
    @ObservedObject var vm: CalculatorViewModel

    // Scientific rows (left panel) — 5 columns of scientific buttons
    private let sciRows: [[CalcButton]] = [
        [.degRad, .sin,   .cos,    .tan,    .pi    ],
        [.square, .asin,  .acos,   .atan,   .eConst],
        [.cube,   .sqrt,  .cbrt,   .log,    .ln    ],
        [.power,  .tenPow,.ePow,   .factorial, .openParen],
    ]

    // Basic rows (right panel) — 4 columns standard layout
    private let basicRows: [[CalcButton]] = [
        [.clear,    .negate,   .percent, .divide  ],
        [.digit(7), .digit(8), .digit(9), .multiply],
        [.digit(4), .digit(5), .digit(6), .subtract],
        [.digit(1), .digit(2), .digit(3), .add     ],
        [.digit(0), .decimal,  .equals             ],
    ]

    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 8
            let totalCols = 9   // 5 sci + 4 basic
            let buttonSize = (geo.size.width - spacing * CGFloat(totalCols - 1)) / CGFloat(totalCols)
            let buttonH   = (geo.size.height - spacing * 4) / 5   // 5 rows

            HStack(alignment: .top, spacing: spacing) {
                // Scientific panel (5 cols × 4 rows, no bottom row)
                VStack(spacing: spacing) {
                    ForEach(sciRows.indices, id: \.self) { rowIdx in
                        HStack(spacing: spacing) {
                            ForEach(sciRows[rowIdx].indices, id: \.self) { colIdx in
                                let btn = sciRows[rowIdx][colIdx]
                                CalcButtonView(
                                    button: btn,
                                    category: .scientific,
                                    dynamicLabel: btn == .degRad ? vm.angleLabel : nil
                                ) { vm.tap(btn) }
                                .frame(width: buttonSize, height: buttonH)
                            }
                        }
                    }
                    Spacer()   // fill the 5th row gap
                }
                .frame(width: buttonSize * 5 + spacing * 4)

                // Basic panel (4 cols × 5 rows)
                VStack(spacing: spacing) {
                    ForEach(basicRows.indices, id: \.self) { rowIdx in
                        HStack(spacing: spacing) {
                            let row = basicRows[rowIdx]
                            ForEach(row.indices, id: \.self) { colIdx in
                                let btn = row[colIdx]
                                if btn == .digit(0) {
                                    CalcButtonView(
                                        button: btn,
                                        category: basicCategory(for: btn)
                                    ) { vm.tap(btn) }
                                    .frame(width: buttonSize * 2 + spacing, height: buttonH)
                                } else if rowIdx == basicRows.count - 1 && colIdx == 0 {
                                    EmptyView()
                                } else {
                                    CalcButtonView(
                                        button: btn,
                                        category: basicCategory(for: btn)
                                    ) { vm.tap(btn) }
                                    .frame(width: buttonSize, height: buttonH)
                                }
                            }
                        }
                    }
                }
                .frame(width: buttonSize * 4 + spacing * 3)
            }
        }
    }

    private func basicCategory(for button: CalcButton) -> ButtonCategory {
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
        ScientificKeypadView(vm: CalculatorViewModel())
            .padding()
    }
    .previewInterfaceOrientation(.landscapeLeft)
}
