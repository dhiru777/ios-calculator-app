import SwiftUI
import UIKit

// MARK: - Button Definition

enum CalcButton: Hashable {
    // Digits
    case digit(Int)
    case decimal

    // Basic operations
    case add, subtract, multiply, divide
    case equals
    case clear       // AC
    case negate      // +/−
    case percent     // %

    // Scientific
    case sin, cos, tan
    case asin, acos, atan
    case log, ln
    case square, cube, power
    case sqrt, cbrt
    case tenPow, ePow
    case factorial
    case pi, eConst
    case openParen, closeParen
    case degRad      // toggle DEG/RAD

    var displayLabel: String {
        switch self {
        case .digit(let n):  return "\(n)"
        case .decimal:       return "."
        case .add:           return "+"
        case .subtract:      return "−"
        case .multiply:      return "×"
        case .divide:        return "÷"
        case .equals:        return "="
        case .clear:         return "AC"
        case .negate:        return "+/−"
        case .percent:       return "%"
        case .sin:           return "sin"
        case .cos:           return "cos"
        case .tan:           return "tan"
        case .asin:          return "sin⁻¹"
        case .acos:          return "cos⁻¹"
        case .atan:          return "tan⁻¹"
        case .log:           return "log"
        case .ln:            return "ln"
        case .square:        return "x²"
        case .cube:          return "x³"
        case .power:         return "xʸ"
        case .sqrt:          return "√x"
        case .cbrt:          return "∛x"
        case .tenPow:        return "10ˣ"
        case .ePow:          return "eˣ"
        case .factorial:     return "n!"
        case .pi:            return "π"
        case .eConst:        return "e"
        case .openParen:     return "("
        case .closeParen:    return ")"
        case .degRad:        return "DEG"   // overridden dynamically
        }
    }
}

// MARK: - CalculatorViewModel

@MainActor
final class CalculatorViewModel: ObservableObject {

    // MARK: Published State

    @Published private(set) var displayText: String = "0"
    @Published private(set) var isScientificMode: Bool = false
    @Published private(set) var angleUnit: AngleUnit = .degrees
    @Published private(set) var expressionText: String = ""   // top expression line

    // MARK: Private State

    private var currentInput: String = "0"
    private var pendingLHS: Decimal?
    private var pendingOperation: Operation?
    private var justEvaluated: Bool = false
    private var hasError: Bool = false

    private let maxInputLength = 15
    private let haptics = UIImpactFeedbackGenerator(style: .light)

    // MARK: - Mode

    func setScientificMode(_ enabled: Bool) {
        isScientificMode = enabled
    }

    var angleLabel: String {
        angleUnit == .degrees ? "DEG" : "RAD"
    }

    // MARK: - Button Tap Handler

    func tap(_ button: CalcButton) {
        haptics.impactOccurred()

        // If there's an error, only AC clears it
        if hasError && button != .clear { return }

        switch button {
        case .digit(let n):
            inputDigit(n)
        case .decimal:
            inputDecimal()
        case .clear:
            reset()
        case .negate:
            applyNegate()
        case .percent:
            applyPercent()
        case .add:
            applyOperation(.add)
        case .subtract:
            applyOperation(.subtract)
        case .multiply:
            applyOperation(.multiply)
        case .divide:
            applyOperation(.divide)
        case .power:
            applyOperation(.power)
        case .equals:
            evaluatePending()
        case .sin:
            applyUnary { CalculatorEngine.sine($0, unit: self.angleUnit) }
        case .cos:
            applyUnary { CalculatorEngine.cosine($0, unit: self.angleUnit) }
        case .tan:
            applyUnary { CalculatorEngine.tangent($0, unit: self.angleUnit) }
        case .asin:
            applyUnary { CalculatorEngine.arcSine($0, unit: self.angleUnit) }
        case .acos:
            applyUnary { CalculatorEngine.arcCosine($0, unit: self.angleUnit) }
        case .atan:
            applyUnary { CalculatorEngine.arcTangent($0, unit: self.angleUnit) }
        case .log:
            applyUnary { CalculatorEngine.log10($0) }
        case .ln:
            applyUnary { CalculatorEngine.naturalLog($0) }
        case .square:
            applyUnary { CalculatorEngine.square($0) }
        case .cube:
            applyUnary { CalculatorEngine.cube($0) }
        case .sqrt:
            applyUnary { CalculatorEngine.squareRoot($0) }
        case .cbrt:
            applyUnary { CalculatorEngine.cubeRoot($0) }
        case .tenPow:
            applyUnary { CalculatorEngine.tenPower($0) }
        case .ePow:
            applyUnary { CalculatorEngine.ePower($0) }
        case .factorial:
            applyUnary { CalculatorEngine.factorial($0) }
        case .pi:
            insertConstant(CalculatorEngine.pi, label: "π")
        case .eConst:
            insertConstant(CalculatorEngine.e, label: "e")
        case .openParen, .closeParen:
            break   // parentheses reserved for future full-expression parser
        case .degRad:
            angleUnit = (angleUnit == .degrees) ? .radians : .degrees
            updateDisplay()
        }
    }

    // MARK: - Input Helpers

    private func inputDigit(_ n: Int) {
        guard currentInput.count < maxInputLength else { return }

        if justEvaluated || currentInput == "0" {
            currentInput = "\(n)"
            justEvaluated = false
        } else {
            currentInput += "\(n)"
        }
        updateDisplay()
    }

    private func inputDecimal() {
        if justEvaluated {
            currentInput = "0."
            justEvaluated = false
        } else if !currentInput.contains(".") {
            currentInput += "."
        }
        updateDisplay()
    }

    private func reset() {
        currentInput = "0"
        pendingLHS = nil
        pendingOperation = nil
        justEvaluated = false
        hasError = false
        expressionText = ""
        updateDisplay()
    }

    private func applyNegate() {
        guard let val = Decimal(string: currentInput) else { return }
        let negated = CalculatorEngine.negate(val)
        currentInput = CalculatorEngine.formatForDisplay(negated)
        updateDisplay()
    }

    private func applyPercent() {
        guard let val = Decimal(string: currentInput) else { return }
        let result = CalculatorEngine.percentage(val)
        currentInput = CalculatorEngine.formatForDisplay(result)
        updateDisplay()
    }

    // MARK: - Binary Operations

    private func applyOperation(_ op: Operation) {
        // If we already have a pending op + lhs, evaluate it first (chained ops)
        if let lhs = pendingLHS, let pendingOp = pendingOperation {
            guard let rhs = Decimal(string: currentInput) else { return }
            let result = CalculatorEngine.evaluate(lhs: lhs, operation: pendingOp, rhs: rhs)
            switch result {
            case .success(let val):
                pendingLHS = val
                expressionText = "\(CalculatorEngine.formatForDisplay(val)) \(op.symbol)"
                currentInput = CalculatorEngine.formatForDisplay(val)
            case .failure(let err):
                showError(err)
                return
            }
        } else {
            guard let lhs = Decimal(string: currentInput) else { return }
            pendingLHS = lhs
            expressionText = "\(currentInput) \(op.symbol)"
        }
        pendingOperation = op
        justEvaluated = true
        updateDisplay()
    }

    private func evaluatePending() {
        guard let lhs = pendingLHS,
              let op = pendingOperation,
              let rhs = Decimal(string: currentInput) else { return }

        expressionText = "\(CalculatorEngine.formatForDisplay(lhs)) \(op.symbol) \(currentInput) ="
        let result = CalculatorEngine.evaluate(lhs: lhs, operation: op, rhs: rhs)
        switch result {
        case .success(let val):
            currentInput = CalculatorEngine.formatForDisplay(val)
            pendingLHS = nil
            pendingOperation = nil
            justEvaluated = true
        case .failure(let err):
            showError(err)
        }
        updateDisplay()
    }

    // MARK: - Unary Operations

    private func applyUnary(_ fn: (Decimal) -> Result<Decimal, CalculatorError>) {
        guard let val = Decimal(string: currentInput) else { return }
        let result = fn(val)
        switch result {
        case .success(let r):
            currentInput = CalculatorEngine.formatForDisplay(r)
            justEvaluated = true
        case .failure(let err):
            showError(err)
        }
        updateDisplay()
    }

    private func insertConstant(_ value: Decimal, label: String) {
        currentInput = CalculatorEngine.formatForDisplay(value)
        justEvaluated = false
        updateDisplay()
    }

    // MARK: - Error

    private func showError(_ error: CalculatorError) {
        hasError = true
        switch error {
        case .divisionByZero: displayText = "÷0 Error"
        case .overflow:       displayText = "Overflow"
        case .domainError:    displayText = "Domain Error"
        case .factorialDomain: displayText = "Invalid Input"
        case .invalidInput:   displayText = "Error"
        }
    }

    // MARK: - Display Update

    private func updateDisplay() {
        displayText = currentInput
    }
}

// MARK: - Operation Symbol Extension

private extension Operation {
    var symbol: String {
        switch self {
        case .add:      return "+"
        case .subtract: return "−"
        case .multiply: return "×"
        case .divide:   return "÷"
        case .power:    return "^"
        }
    }
}
