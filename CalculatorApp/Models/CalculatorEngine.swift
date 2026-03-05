import Foundation

// MARK: - Error Types

enum CalculatorError: Error, Equatable {
    case divisionByZero
    case invalidInput
    case overflow
    case domainError       // e.g. sqrt of negative, log of non-positive
    case factorialDomain   // negative or non-integer input
}

// MARK: - Operation Precedence (for chained ops)

enum Operation: Equatable {
    case add, subtract, multiply, divide
    case power             // xʸ

    var precedence: Int {
        switch self {
        case .add, .subtract: return 1
        case .multiply, .divide: return 2
        case .power: return 3
        }
    }
}

// MARK: - Angle Unit

enum AngleUnit {
    case degrees, radians

    func toRadians(_ value: Decimal) -> Double {
        let d = NSDecimalNumber(decimal: value).doubleValue
        return self == .degrees ? d * .pi / 180.0 : d
    }
}

// MARK: - Calculator Engine

/// Pure math logic — no UI dependencies, fully testable.
struct CalculatorEngine {

    // MARK: Basic Arithmetic

    static func add(_ a: Decimal, _ b: Decimal) -> Result<Decimal, CalculatorError> {
        let result = a + b
        return checkOverflow(result)
    }

    static func subtract(_ a: Decimal, _ b: Decimal) -> Result<Decimal, CalculatorError> {
        let result = a - b
        return checkOverflow(result)
    }

    static func multiply(_ a: Decimal, _ b: Decimal) -> Result<Decimal, CalculatorError> {
        let result = a * b
        return checkOverflow(result)
    }

    static func divide(_ a: Decimal, _ b: Decimal) -> Result<Decimal, CalculatorError> {
        guard b != 0 else { return .failure(.divisionByZero) }
        var result = Decimal()
        var av = a
        var bv = b
        NSDecimalDivide(&result, &av, &bv, .plain)
        return checkOverflow(result)
    }

    static func percentage(_ a: Decimal) -> Decimal {
        return a / 100
    }

    static func negate(_ a: Decimal) -> Decimal {
        return -a
    }

    // MARK: Powers & Roots

    static func square(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        return multiply(a, a)
    }

    static func cube(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        let sq = a * a
        return multiply(sq, a)
    }

    static func power(_ base: Decimal, _ exp: Decimal) -> Result<Decimal, CalculatorError> {
        let b = NSDecimalNumber(decimal: base).doubleValue
        let e = NSDecimalNumber(decimal: exp).doubleValue
        let result = pow(b, e)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    static func squareRoot(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        guard a >= 0 else { return .failure(.domainError) }
        let d = NSDecimalNumber(decimal: a).doubleValue
        let result = sqrt(d)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    static func cubeRoot(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: a).doubleValue
        // cbrt handles negative numbers correctly
        let result = cbrt(d)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    static func tenPower(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        return power(10, a)
    }

    static func ePower(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: a).doubleValue
        let result = exp(d)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    // MARK: Logarithms

    static func log10(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        guard a > 0 else { return .failure(.domainError) }
        let d = NSDecimalNumber(decimal: a).doubleValue
        return .success(Decimal(Foundation.log10(d)))
    }

    static func naturalLog(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        guard a > 0 else { return .failure(.domainError) }
        let d = NSDecimalNumber(decimal: a).doubleValue
        return .success(Decimal(log(d)))
    }

    // MARK: Trigonometry

    static func sine(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let radians = unit.toRadians(a)
        let result = sin(radians)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    static func cosine(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let radians = unit.toRadians(a)
        let result = cos(radians)
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    static func tangent(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let radians = unit.toRadians(a)
        // tan is undefined at π/2 + nπ — check with tolerance
        let cosVal = cos(radians)
        guard abs(cosVal) > 1e-10 else { return .failure(.domainError) }
        let result = tan(radians)
        guard result.isFinite else { return .failure(.domainError) }
        return .success(Decimal(result))
    }

    static func arcSine(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: a).doubleValue
        guard d >= -1 && d <= 1 else { return .failure(.domainError) }
        var result = asin(d)
        if unit == .degrees { result = result * 180.0 / .pi }
        return .success(Decimal(result))
    }

    static func arcCosine(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: a).doubleValue
        guard d >= -1 && d <= 1 else { return .failure(.domainError) }
        var result = acos(d)
        if unit == .degrees { result = result * 180.0 / .pi }
        return .success(Decimal(result))
    }

    static func arcTangent(_ a: Decimal, unit: AngleUnit) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: a).doubleValue
        var result = atan(d)
        if unit == .degrees { result = result * 180.0 / .pi }
        return .success(Decimal(result))
    }

    // MARK: Factorial

    /// Supports integers 0–170 (beyond that Double overflows)
    static func factorial(_ a: Decimal) -> Result<Decimal, CalculatorError> {
        guard a >= 0 else { return .failure(.factorialDomain) }
        // Must be a whole number
        let d = NSDecimalNumber(decimal: a).doubleValue
        guard d == floor(d) else { return .failure(.factorialDomain) }
        let n = Int(d)
        guard n <= 170 else { return .failure(.overflow) }
        if n == 0 || n == 1 { return .success(1) }
        var result = 1.0
        for i in 2...n {
            result *= Double(i)
        }
        guard result.isFinite else { return .failure(.overflow) }
        return .success(Decimal(result))
    }

    // MARK: Constants

    static let pi: Decimal = Decimal(Double.pi)
    static let e: Decimal  = Decimal(M_E)

    // MARK: Expression Evaluation

    /// Evaluates a simple two-operand expression with an operation.
    static func evaluate(
        lhs: Decimal,
        operation: Operation,
        rhs: Decimal
    ) -> Result<Decimal, CalculatorError> {
        switch operation {
        case .add:      return add(lhs, rhs)
        case .subtract: return subtract(lhs, rhs)
        case .multiply: return multiply(lhs, rhs)
        case .divide:   return divide(lhs, rhs)
        case .power:    return power(lhs, rhs)
        }
    }

    // MARK: Display Formatting

    /// Formats a Decimal for display: max 10 significant digits,
    /// switches to scientific notation for very large/small values.
    static func formatForDisplay(_ value: Decimal, maxDigits: Int = 10) -> String {
        let d = NSDecimalNumber(decimal: value).doubleValue

        if value.isNaN || d.isNaN { return "Error" }
        if d.isInfinite { return d > 0 ? "∞" : "-∞" }

        // Use scientific notation for numbers outside comfortable range
        let absD = abs(d)
        if absD != 0 && (absD >= 1e10 || absD < 1e-6) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .scientific
            formatter.maximumSignificantDigits = maxDigits
            formatter.exponentSymbol = "e"
            return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "Error"
        }

        // Remove trailing zeros after decimal point
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = maxDigits
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSDecimalNumber(decimal: value)) ?? "Error"
    }

    // MARK: Private Helpers

    private static func checkOverflow(_ value: Decimal) -> Result<Decimal, CalculatorError> {
        let d = NSDecimalNumber(decimal: value).doubleValue
        if d.isNaN || value.isNaN { return .failure(.overflow) }
        if d.isInfinite { return .failure(.overflow) }
        return .success(value)
    }
}
