import XCTest
@testable import HabitCore

final class HabitArchiveTests: XCTestCase {
    func testDefaultNotArchived() {
        XCTAssertFalse(Habit(name: "물").isArchived)
    }

    func testActiveAndArchivedSplit() {
        let a = Habit(name: "물", sortIndex: 0)
        let b = Habit(name: "조깅", sortIndex: 1)
        let c = Habit(name: "독서", sortIndex: 2)
        HabitArchive.archive(b)
        XCTAssertEqual(HabitArchive.active([a, b, c]).map(\.name), ["물", "독서"])
        XCTAssertEqual(HabitArchive.archived([a, b, c]).map(\.name), ["조깅"])
    }

    func testArchiveKeepsCheckIns() {
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let h = Habit(name: "조깅", checkIns: [day])
        HabitArchive.archive(h)
        XCTAssertEqual(h.checkIns, [day])
    }

    func testRestoreGoesToEnd() {
        let a = Habit(name: "물", sortIndex: 0)
        let b = Habit(name: "조깅", sortIndex: 1)
        let c = Habit(name: "독서", sortIndex: 2)
        HabitArchive.archive(b)
        HabitArchive.restore(b, among: [a, b, c])
        XCTAssertFalse(b.isArchived)
        XCTAssertGreaterThan(b.sortIndex, c.sortIndex)
        XCTAssertEqual(HabitArchive.active([a, b, c]).count, 3)
    }
}
