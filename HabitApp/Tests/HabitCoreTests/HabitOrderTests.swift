import XCTest
@testable import HabitCore

final class HabitOrderTests: XCTestCase {
    let base = ["물", "산책", "독서", "명상"]

    func testMoveFirstToEnd() {
        XCTAssertEqual(HabitOrder.moved(base, from: [0], to: 4), ["산책", "독서", "명상", "물"])
    }

    func testMoveLastToTop() {
        XCTAssertEqual(HabitOrder.moved(base, from: [3], to: 0), ["명상", "물", "산책", "독서"])
    }

    func testMoveDownByOne() {
        XCTAssertEqual(HabitOrder.moved(base, from: [1], to: 3), ["물", "독서", "산책", "명상"])
    }

    func testMoveTwoAtOnce() {
        XCTAssertEqual(HabitOrder.moved(base, from: [0, 2], to: 4), ["산책", "명상", "물", "독서"])
    }

    func testSamePlaceNoChange() {
        XCTAssertEqual(HabitOrder.moved(base, from: [1], to: 1), base)
        XCTAssertEqual(HabitOrder.moved(base, from: [1], to: 2), base)
    }

    func testOutOfRangeIgnored() {
        XCTAssertEqual(HabitOrder.moved(base, from: [9], to: 0), base)
        XCTAssertEqual(HabitOrder.moved(base, from: [0], to: 99), ["산책", "독서", "명상", "물"])
        XCTAssertEqual(HabitOrder.moved([String](), from: [0], to: 0), [])
    }

    func testSortIndices() {
        XCTAssertEqual(HabitOrder.sortIndices(count: 3), [0, 1, 2])
        XCTAssertEqual(HabitOrder.sortIndices(count: 0), [])
    }
}
