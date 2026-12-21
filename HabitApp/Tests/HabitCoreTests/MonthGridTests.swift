import XCTest
@testable import HabitCore

final class MonthGridTests: XCTestCase {
    private func cal(firstWeekday: Int = 1) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        c.locale = Locale(identifier: "ko_KR")
        c.firstWeekday = firstWeekday
        return c
    }

    private func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ c: Calendar) -> Date {
        c.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    // 2026년 12월 1일은 화요일
    func testLeadingBlanksFollowWeekStart() {
        let sun = cal(firstWeekday: 1), mon = cal(firstWeekday: 2)
        XCTAssertEqual(MonthGrid.leadingBlanks(at(2026, 12, 15, 12, sun), calendar: sun), 2)
        XCTAssertEqual(MonthGrid.leadingBlanks(at(2026, 12, 15, 12, mon), calendar: mon), 1)
        let cells = MonthGrid.cells(at(2026, 12, 15, 12, sun), calendar: sun)
        XCTAssertEqual(cells.count, 2 + 31)
        XCTAssertNil(cells[0])
        XCTAssertEqual(sun.component(.day, from: cells[2]!), 1)
    }

    func testLeapFebruary() {
        let c = cal()
        XCTAssertEqual(MonthGrid.daysInMonth(at(2028, 2, 10, 12, c), calendar: c), 29)
        XCTAssertEqual(MonthGrid.daysInMonth(at(2026, 2, 10, 12, c), calendar: c), 28)
    }

    func testCheckedDaysOnlyThisMonthOnce() {
        let c = cal()
        let ins = [at(2026, 12, 1, 8, c), at(2026, 12, 1, 21, c), at(2026, 12, 20, 12, c),
                   at(2026, 11, 30, 23, c), at(2027, 1, 1, 0, c)]
        XCTAssertEqual(MonthGrid.checkedDays(ins, month: at(2026, 12, 5, 12, c), calendar: c), 2)
    }

    func testShiftAcrossYear() {
        let c = cal()
        let next = MonthGrid.shift(at(2026, 12, 21, 12, c), by: 1, calendar: c)
        XCTAssertEqual(MonthGrid.title(next, calendar: c), "2027년 1월")
        XCTAssertEqual(c.component(.day, from: next), 1)
        let prev = MonthGrid.shift(at(2026, 1, 31, 12, c), by: -1, calendar: c)
        XCTAssertEqual(MonthGrid.title(prev, calendar: c), "2025년 12월")
    }

    func testWeekdayHeadersRotate() {
        XCTAssertEqual(MonthGrid.weekdayHeaders(calendar: cal(firstWeekday: 1)).first, "일")
        XCTAssertEqual(MonthGrid.weekdayHeaders(calendar: cal(firstWeekday: 2)).first, "월")
        XCTAssertEqual(MonthGrid.weekdayHeaders(calendar: cal(firstWeekday: 2)).last, "일")
    }
}
