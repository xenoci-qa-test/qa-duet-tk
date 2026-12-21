import XCTest
@testable import HabitCore

final class WidgetArchiveTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testArchivedLeftOutOfCountsAndDots() {
        let water = Habit(name: "물", checkIns: [at(21)], createdAt: at(1), colorName: "blue")
        let run = Habit(name: "조깅", checkIns: [at(21)], createdAt: at(1), colorName: "orange", isArchived: true)
        let read = Habit(name: "독서", checkIns: [], createdAt: at(1), colorName: "pink")
        let s = WidgetRefresh.snapshot(habits: [water, run, read], today: at(21), storedWeekStart: 2, calendar: cal)
        XCTAssertEqual(s.total, 2)
        XCTAssertEqual(s.done, 1)
        XCTAssertEqual(s.colors, ["blue", "pink"])
        XCTAssertEqual(s.doneFlags, [true, false])
    }

    func testAllArchivedShowsNoHabits() {
        let a = Habit(name: "물", checkIns: [at(21)], createdAt: at(1), isArchived: true)
        let s = WidgetRefresh.snapshot(habits: [a], today: at(21), storedWeekStart: 2, calendar: cal)
        XCTAssertEqual(s.total, 0)
        XCTAssertEqual(TodaySummary.label(done: s.done, total: s.total), "습관 없음")
    }

    func testFilteringTwiceSameResult() {
        let a = Habit(name: "물", checkIns: [at(21)], createdAt: at(1))
        let b = Habit(name: "조깅", createdAt: at(1), isArchived: true)
        let once = WidgetRefresh.snapshot(habits: [a, b], today: at(21), storedWeekStart: 2, calendar: cal)
        let twice = WidgetRefresh.snapshot(habits: HabitArchive.active([a, b]), today: at(21), storedWeekStart: 2, calendar: cal)
        XCTAssertEqual(once.total, twice.total)
        XCTAssertEqual(once.done, twice.done)
        XCTAssertEqual(once.colors, twice.colors)
    }
}
