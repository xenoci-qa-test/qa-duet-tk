import XCTest
@testable import HabitCore

final class CheckInToggleTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int, _ m: Int = 0) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h, minute: m))!
    }

    func testToggleTwiceSameDayRestores() {
        let base = [at(21, 9), at(22, 9)]
        let once = CheckIn.toggleToday(base, now: at(23, 9), calendar: cal)
        let twice = CheckIn.toggleToday(once, now: at(23, 9, 5), calendar: cal)
        XCTAssertEqual(once.count, 3)
        XCTAssertEqual(twice, base)
    }

    func testYesterdayOnlyAddsToday() {
        let result = CheckIn.toggleToday([at(22, 21)], now: at(23, 8), calendar: cal)
        XCTAssertEqual(result.count, 2)
        XCTAssertTrue(CheckIn.isChecked(result, on: at(23, 8), calendar: cal))
    }

    func testEmptyAddsToday() {
        XCTAssertEqual(CheckIn.toggleToday([], now: at(23, 8), calendar: cal).count, 1)
    }

    // 습관 셋 중 하나만 밀면 위젯 오늘 숫자가 정확히 하나 늘어남
    func testSwipeOneOfThreeUpdatesTodayCount() {
        let now = at(23, 12)
        var all: [[Date]] = [[at(23, 8)], [at(22, 8)], []]
        XCTAssertEqual(WidgetSnapshot.make(checkIns: all, today: now, calendar: cal).done, 1)
        all[1] = CheckIn.toggleToday(all[1], now: now, calendar: cal)
        let after = WidgetSnapshot.make(checkIns: all, today: now, calendar: cal)
        XCTAssertEqual(after.done, 2)
        XCTAssertEqual(WidgetSnapshot.label(after, today: now, calendar: cal), "2/3")
    }

    func testSwipeCancelLowersTodayCount() {
        let now = at(23, 12)
        var all: [[Date]] = [[at(23, 8)], [at(23, 9)]]
        all[0] = CheckIn.toggleToday(all[0], now: now, calendar: cal)
        XCTAssertEqual(WidgetSnapshot.make(checkIns: all, today: now, calendar: cal).done, 1)
    }
}
