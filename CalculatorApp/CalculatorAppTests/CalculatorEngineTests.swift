import XCTest
@testable import CalculatorApp

final class CalculatorEngineTests: XCTestCase {

    // MARK: - Basic Arithmetic

    func testAddition() {
        XCTAssertEqual(CalculatorEngine.add(2, 3), .success(5))
        XCTAssertEqual(CalculatorEngine.add(-1, 1), .success(0))
        XCTAssertEqual(CalculatorEngine.add(0, 0), .success(0))
        XCTAssertEqual(CalculatorEngine.add(Decimal(0.1), Decimal(0.2)), .success(Decimal(string: "0.3")!))
    }

    func testSubtraction() {
        XCTAssertEqual(CalculatorEngine.subtract(10, 4), .success(6))
        XCTAssertEqual(CalculatorEngine.subtract(0, 5), .success(-5))
    }

    func testMultiplication() {
        XCTAssertEqual(CalculatorEngine.multiply(3, 4), .success(12))
        XCTAssertEqual(CalculatorEngine.multiply(-3, 4), .success(-12))
        XCTAssertEqual(CalculatorEngine.multiply(0, 999), .success(0))
    }

    func testDivision() {
        XCTAssertEqual(CalculatorEngine.divide(10, 2), .success(5))
        XCTAssertEqual(CalculatorEngine.divide(-9, 3), .success(-3))
    }

    func testDivisionByZero() {
        XCTAssertEqual(CalculatorEngine.divide(5, 0), .failure(.divisionByZero))
        XCTAssertEqual(CalculatorEngine.divide(0, 0), .failure(.divisionByZero))
    }

    func testPercentage() {
        XCTAssertEqual(CalculatorEngine.percentage(50), Decimal(string: "0.5")!)
        XCTAssertEqual(CalculatorEngine.percentage(100), 1)
    }

    func testNegate() {
        XCTAssertEqual(CalculatorEngine.negate(5), -5)
        XCTAssertEqual(CalculatorEngine.negate(-3), 3)
        XCTAssertEqual(CalculatorEngine.negate(0), 0)
    }

    // MARK: - Powers & Roots

    func testSquare() {
        XCTAssertEqual(CalculatorEngine.square(4), .success(16))
        XCTAssertEqual(CalculatorEngine.square(-3), .success(9))
        XCTAssertEqual(CalculatorEngine.square(0), .success(0))
    }

    func testCube() {
        XCTAssertEqual(CalculatorEngine.cube(3), .success(27))
        XCTAssertEqual(CalculatorEngine.cube(-2), .success(-8))
    }

    func testSquareRoot() {
        XCTAssertEqual(CalculatorEngine.squareRoot(9), .success(3))
        XCTAssertEqual(CalculatorEngine.squareRoot(0), .success(0))
    }

    func testSquareRootOfNegative() {
        XCTAssertEqual(CalculatorEngine.squareRoot(-1), .failure(.domainError))
    }

    func testCubeRoot() {
        let result = CalculatorEngine.cubeRoot(27)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(3), accuracy: Decimal(1e-9))
        } else {
            XCTFail("Expected success")
        }
    }

    func testCubeRootNegative() {
        let result = CalculatorEngine.cubeRoot(-8)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(-2), accuracy: Decimal(1e-9))
        } else {
            XCTFail("Expected success for negative cube root")
        }
    }

    func testPower() {
        let result = CalculatorEngine.power(2, 10)
        XCTAssertEqual(result, .success(Decimal(1024)))
    }

    // MARK: - Logarithms

    func testLog10() {
        let result = CalculatorEngine.log10(100)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(2), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testLog10OfNonPositive() {
        XCTAssertEqual(CalculatorEngine.log10(0), .failure(.domainError))
        XCTAssertEqual(CalculatorEngine.log10(-5), .failure(.domainError))
    }

    func testNaturalLog() {
        let result = CalculatorEngine.naturalLog(CalculatorEngine.e)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(1), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testNaturalLogOfNonPositive() {
        XCTAssertEqual(CalculatorEngine.naturalLog(0), .failure(.domainError))
    }

    // MARK: - Trigonometry (Degrees)

    func testSineDegrees() {
        let result = CalculatorEngine.sine(30, unit: .degrees)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(0.5), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testCosineDegrees() {
        let result = CalculatorEngine.cosine(60, unit: .degrees)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(0.5), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testTangentDegrees() {
        let result = CalculatorEngine.tangent(45, unit: .degrees)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(1), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testTangentUndefined() {
        // tan(90°) is undefined
        XCTAssertEqual(CalculatorEngine.tangent(90, unit: .degrees), .failure(.domainError))
    }

    // MARK: - Inverse Trig

    func testArcSine() {
        let result = CalculatorEngine.arcSine(Decimal(0.5), unit: .degrees)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(30), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    func testArcSineDomainError() {
        XCTAssertEqual(CalculatorEngine.arcSine(2, unit: .degrees), .failure(.domainError))
    }

    func testArcCosine() {
        let result = CalculatorEngine.arcCosine(Decimal(0.5), unit: .degrees)
        if case .success(let val) = result {
            XCTAssertEqual(val, Decimal(60), accuracy: Decimal(1e-9))
        } else {
            XCTFail()
        }
    }

    // MARK: - Factorial

    func testFactorialZero() {
        XCTAssertEqual(CalculatorEngine.factorial(0), .success(1))
    }

    func testFactorialOne() {
        XCTAssertEqual(CalculatorEngine.factorial(1), .success(1))
    }

    func testFactorialFive() {
        XCTAssertEqual(CalculatorEngine.factorial(5), .success(120))
    }

    func testFactorialNegative() {
        XCTAssertEqual(CalculatorEngine.factorial(-1), .failure(.factorialDomain))
    }

    func testFactorialNonInteger() {
        XCTAssertEqual(CalculatorEngine.factorial(Decimal(2.5)), .failure(.factorialDomain))
    }

    func testFactorialOverflow() {
        XCTAssertEqual(CalculatorEngine.factorial(171), .failure(.overflow))
    }

    // MARK: - Constants

    func testPiConstant() {
        let pi = CalculatorEngine.pi
        let d = NSDecimalNumber(decimal: pi).doubleValue
        XCTAssertEqual(d, Double.pi, accuracy: 1e-10)
    }

    func testEConstant() {
        let e = CalculatorEngine.e
        let d = NSDecimalNumber(decimal: e).doubleValue
        XCTAssertEqual(d, M_E, accuracy: 1e-10)
    }

    // MARK: - Display Formatting

    func testFormatWholeNumber() {
        XCTAssertEqual(CalculatorEngine.formatForDisplay(42), "42")
    }

    func testFormatDecimal() {
        XCTAssertEqual(CalculatorEngine.formatForDisplay(Decimal(string: "3.14")!), "3.14")
    }

    func testFormatLargeNumber() {
        let result = CalculatorEngine.formatForDisplay(Decimal(1e12))
        XCTAssertTrue(result.contains("e"), "Large numbers should use scientific notation: \(result)")
    }

    func testFormatSmallNumber() {
        let result = CalculatorEngine.formatForDisplay(Decimal(1e-8))
        XCTAssertTrue(result.contains("e"), "Small numbers should use scientific notation: \(result)")
    }

    // MARK: - Evaluate Helper

    func testEvaluateAdd() {
        XCTAssertEqual(CalculatorEngine.evaluate(lhs: 2, operation: .add, rhs: 3), .success(5))
    }

    func testEvaluateDivideByZero() {
        XCTAssertEqual(CalculatorEngine.evaluate(lhs: 1, operation: .divide, rhs: 0), .failure(.divisionByZero))
    }
}

// MARK: - Decimal Accuracy Helper

private func XCTAssertEqual(_ expression: Decimal, _ expected: Decimal, accuracy: Decimal, _ message: String = "", file: StaticString = #file, line: UInt = #line) {
    let diff = abs(expression - expected)
    XCTAssertTrue(diff <= accuracy, "(\(expression)) is not equal to (\(expected)) +/- \(accuracy). \(message)", file: file, line: line)
}
