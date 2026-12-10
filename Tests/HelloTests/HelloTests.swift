import XCTest
@testable import Hello

final class HelloTests: XCTestCase {
  func testGreet() { XCTAssertEqual(Hello.greet("box"), "Hello, box!") }
}
