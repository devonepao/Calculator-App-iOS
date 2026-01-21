import XCTest
import Combine
@testable import CalculatorPao

final class CalculatorViewModelTests: XCTestCase {
    var vm: CalculatorViewModel!
    var cancellables: Set<AnyCancellable> = []

    override func setUp() {
        super.setUp()
        vm = CalculatorViewModel()
    }

    override func tearDown() {
        vm = nil
        cancellables.removeAll()
        super.tearDown()
    }

    func testDisplayUpdatesOnInput() {
        vm.handleInput(.digit(1))
        vm.handleInput(.digit(2))
        XCTAssertEqual(vm.display, "12")
    }

    func testErrorDisplayedOnDivideByZero() {
        vm.handleInput(.digit(8))
        vm.handleInput(.operation(.divide))
        vm.handleInput(.digit(0))
        vm.handleInput(.equals)
        XCTAssertEqual(vm.display, "Error")
    }

    func testConsecutiveOperators() {
        vm.handleInput(.digit(2))
        vm.handleInput(.operation(.add))
        vm.handleInput(.digit(3))
        vm.handleInput(.operation(.multiply))
        // after pressing multiply, addition should have been evaluated (2+3=5) and pending multiply
        XCTAssertEqual(vm.display, "5")
    }

    func testLeadingZeroHandling() {
        vm.handleInput(.digit(0))
        vm.handleInput(.digit(0))
        vm.handleInput(.digit(5))
        XCTAssertEqual(vm.display, "5")
    }
}
