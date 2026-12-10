import XCTest
@testable import QAApp

final class QAAppTests: XCTestCase {
  func testGreeting() { XCTAssertEqual(Greeting.text, "XenoCI QA") }
}
