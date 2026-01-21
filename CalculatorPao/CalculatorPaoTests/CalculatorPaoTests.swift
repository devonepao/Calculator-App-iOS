//
//  CalculatorPaoTests.swift
//  CalculatorPaoTests
//
//  Created by Harshit Yadav on 1/22/26.
//

import XCTest
@testable import CalculatorPao

@MainActor
final class CalculatorPaoTests: XCTestCase {

    func testAppModuleLoads() {
        XCTAssertNotNil(CalculatorViewModel())
    }
}
