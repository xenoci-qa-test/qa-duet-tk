import XCTest
@testable import HabitCore

final class FirstRunTests: XCTestCase {
    func testNoHabitsShowsFirstHabitTip() {
        let m = FirstRun.message(activeCount: 0, archivedCount: 0)
        XCTAssertEqual(m?.hasPrefix("첫 습관을"), true)
    }

    func testOnlyArchivedPointsToArchive() {
        let m = FirstRun.message(activeCount: 0, archivedCount: 2)
        XCTAssertEqual(m?.hasPrefix("모든 습관이 보관함에"), true)
    }

    func testHasHabitsShowsNothing() {
        XCTAssertNil(FirstRun.message(activeCount: 1, archivedCount: 0))
        XCTAssertNil(FirstRun.message(activeCount: 3, archivedCount: 2))
    }
}
