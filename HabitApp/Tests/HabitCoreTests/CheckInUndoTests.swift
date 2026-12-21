import XCTest
@testable import HabitCore

final class CheckInUndoTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int, _ m: Int = 0, _ s: Int = 0) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h, minute: m, second: s))!
    }

    func testRemovesOnlyToday() {
        let result = CheckIn.removeToday([at(22, 21), at(23, 9)], now: at(23, 18), calendar: cal)
        XCTAssertEqual(result, [at(22, 21)])
        XCTAssertFalse(CheckIn.isChecked(result, on: at(23, 18), calendar: cal))
    }

    func testNothingTodayIsUnchanged() {
        let days = [at(21, 8), at(22, 8)]
        XCTAssertEqual(CheckIn.removeToday(days, now: at(23, 8), calendar: cal), days)
    }

    func testRemovesOldDuplicatesOfToday() {
        let result = CheckIn.removeToday([at(23, 9), at(22, 9), at(23, 10)], now: at(23, 23, 59, 59), calendar: cal)
        XCTAssertEqual(result, [at(22, 9)])
    }

    func testAddThenUndoRestores() {
        let before = [at(21, 9), at(22, 9)]
        let checked = CheckIn.addToday(before, now: at(23, 9), calendar: cal)
        let undone = CheckIn.removeToday(checked, now: at(23, 20), calendar: cal)
        XCTAssertEqual(undone, before)
    }

    func testUndoAfterMidnightDoesNotTouchYesterday() {
        let result = CheckIn.removeToday([at(23, 23, 59, 59)], now: at(24, 0, 0, 1), calendar: cal)
        XCTAssertEqual(result.count, 1)
    }

    // 체크 → 취소 → 체크: 오늘 기록 하나, 연속 3→2→3, 위젯 오늘 1→0→1
    func testCheckUndoCheckSequence() {
        let base = [at(21, 9), at(22, 9)]
        let now = at(23, 12)

        let s1 = CheckIn.addToday(base, now: now, calendar: cal)
        XCTAssertEqual(Streak.current(checkIns: s1, today: now, calendar: cal), 3)
        XCTAssertEqual(WidgetSnapshot.make(checkIns: [s1], today: now, calendar: cal).done, 1)

        let s2 = CheckIn.removeToday(s1, now: at(23, 12, 1), calendar: cal)
        XCTAssertEqual(Streak.current(checkIns: s2, today: now, calendar: cal), 2)
        XCTAssertEqual(WidgetSnapshot.make(checkIns: [s2], today: now, calendar: cal).done, 0)

        let s3 = CheckIn.addToday(s2, now: at(23, 12, 2), calendar: cal)
        XCTAssertEqual(s3.filter { cal.isDate($0, inSameDayAs: now) }.count, 1)
        XCTAssertEqual(Streak.current(checkIns: s3, today: now, calendar: cal), 3)
        XCTAssertEqual(WidgetSnapshot.make(checkIns: [s3], today: now, calendar: cal).done, 1)
    }
}
