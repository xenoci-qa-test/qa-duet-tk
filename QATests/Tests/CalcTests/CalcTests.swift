import XCTest
@testable import Calc

final class CalcTests: XCTestCase {
  func testAddPasses() { XCTAssertEqual(Calc.add(2, 2), 4) }
  func testAddFails() { XCTAssertEqual(Calc.add(2, 2), 5, "QA intentional failure") }
}
