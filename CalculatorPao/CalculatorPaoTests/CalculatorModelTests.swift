import XCTest
@testable import CalculatorPao

final class CalculatorModelTests: XCTestCase {

    func testAddition() {
        var calc = Calculator()
        calc.send(.digit(1))
        calc.send(.digit(2)) // 12
        calc.send(.operation(.add))
        calc.send(.digit(3))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "15")
    }

    func testSubtraction() {
        var calc = Calculator()
        calc.send(.digit(5))
        calc.send(.digit(0)) //50
        calc.send(.operation(.subtract))
        calc.send(.digit(2))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "48")
    }

    func testMultiplicationWithDecimal() {
        var calc = Calculator()
        calc.send(.digit(1))
        calc.send(.decimalPoint)
        calc.send(.digit(5)) //1.5
        calc.send(.operation(.multiply))
        calc.send(.digit(2))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "3")
    }

    func testDivision() {
        var calc = Calculator()
        calc.send(.digit(9))
        calc.send(.operation(.divide))
        calc.send(.digit(3))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "3")
    }

    func testDivisionByZero() {
        var calc = Calculator()
        calc.send(.digit(8))
        calc.send(.operation(.divide))
        calc.send(.digit(0))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "Error")
    }

    func testPercent() {
        var calc = Calculator()
        calc.send(.digit(5))
        calc.send(.digit(0))
        calc.send(.percent)
        XCTAssertEqual(calc.currentDisplay(), "0.5")
    }

    func testPlusMinus() {
        var calc = Calculator()
        calc.send(.digit(5))
        calc.send(.plusMinus)
        XCTAssertEqual(calc.currentDisplay(), "-5")
    }

    func testClear() {
        var calc = Calculator()
        calc.send(.digit(1))
        calc.send(.digit(2))
        calc.send(.clear)
        XCTAssertEqual(calc.currentDisplay(), "0")
    }

    func testMultipleDecimalPresses() {
        var calc = Calculator()
        calc.send(.digit(1))
        calc.send(.decimalPoint)
        calc.send(.decimalPoint)
        calc.send(.digit(2))
        XCTAssertEqual(calc.currentDisplay(), "1.2")
    }

    func testRepeatedEquals() {
        var calc = Calculator()
        calc.send(.digit(2))
        calc.send(.operation(.add))
        calc.send(.digit(2))
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "4")
        calc.send(.equals)
        XCTAssertEqual(calc.currentDisplay(), "6")
    }

}
