import XCTest
@testable import HabitCore

final class HabitRenumberTests: XCTestCase {
    func testAllZeroAfterMigrationNeedsRenumber() {
        XCTAssertTrue(HabitOrder.needsRenumber([0, 0, 0]))
    }

    func testCleanOrderDoesNot() {
        XCTAssertFalse(HabitOrder.needsRenumber([0, 1, 2]))
        XCTAssertFalse(HabitOrder.needsRenumber([]))
        XCTAssertFalse(HabitOrder.needsRenumber([0]))
    }

    func testGapsAndNegativesNeedRenumber() {
        XCTAssertTrue(HabitOrder.needsRenumber([0, 2, 5]))
        XCTAssertTrue(HabitOrder.needsRenumber([-1, 0, 1]))
        XCTAssertTrue(HabitOrder.needsRenumber([1, 2, 3]))
    }

    func testRenumberKeepsDisplayOrder() {
        let habits = [Habit(name: "물"), Habit(name: "산책"), Habit(name: "독서")]
        XCTAssertTrue(HabitOrder.needsRenumber(habits.map(\.sortIndex)))
        for (i, h) in habits.enumerated() { h.sortIndex = i }
        XCTAssertEqual(habits.map(\.name), ["물", "산책", "독서"])
        XCTAssertFalse(HabitOrder.needsRenumber(habits.map(\.sortIndex)))
        XCTAssertEqual(HabitOrder.nextIndex(existing: habits.map(\.sortIndex)), 3)
    }
}
