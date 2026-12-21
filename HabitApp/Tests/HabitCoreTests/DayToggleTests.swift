import XCTest
@testable import HabitCore

final class DayToggleTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testAddPastDaySorted() {
        let out = DayToggle.toggle([at(18), at(21)], day: at(19, 3), today: at(21), calendar: cal)
        XCTAssertEqual(out, [at(18), at(19), at(21)])
    }

    func testRemoveAllEntriesOfDay() {
        let out = DayToggle.toggle([at(19, 8), at(19, 22), at(20)], day: at(19), today: at(21), calendar: cal)
        XCTAssertEqual(out, [at(20)])
    }

    func testFutureUnchanged() {
        let ins = [at(20)]
        XCTAssertEqual(DayToggle.toggle(ins, day: at(22), today: at(21, 23), calendar: cal), ins)
        XCTAssertFalse(DayToggle.canToggle(at(22, 0), today: at(21, 23), calendar: cal))
    }

    func testTodayAllowed() {
        XCTAssertTrue(DayToggle.canToggle(at(21, 23), today: at(21, 1), calendar: cal))
        let out = DayToggle.toggle([], day: at(21, 23), today: at(21, 1), calendar: cal)
        XCTAssertEqual(out, [at(21)])
    }

    func testOtherDaysUntouched() {
        let ins = [at(10), at(15, 7)]
        let out = DayToggle.toggle(ins, day: at(12), today: at(21), calendar: cal)
        XCTAssertTrue(out.contains(at(10)))
        XCTAssertTrue(out.contains(at(15, 7)))
        XCTAssertEqual(out.count, 3)
    }
}
