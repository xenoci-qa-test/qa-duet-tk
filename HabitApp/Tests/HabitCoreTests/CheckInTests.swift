import XCTest
@testable import HabitCore

final class CheckInTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int, _ m: Int = 0, _ s: Int = 0) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h, minute: m, second: s))!
    }

    func testSameDayTwiceAddsOnce() {
        let once = CheckIn.addToday([], now: at(23, 9), calendar: cal)
        let twice = CheckIn.addToday(once, now: at(23, 22), calendar: cal)
        XCTAssertEqual(once.count, 1)
        XCTAssertEqual(twice, once)
    }

    func testYesterdayDoesNotBlockToday() {
        let result = CheckIn.addToday([at(22, 21)], now: at(23, 8), calendar: cal)
        XCTAssertEqual(result.count, 2)
        XCTAssertTrue(CheckIn.isChecked(result, on: at(23, 12), calendar: cal))
    }

    func testMidnightBoundary() {
        let beforeMidnight = CheckIn.addToday([], now: at(23, 23, 59, 59), calendar: cal)
        let afterMidnight = CheckIn.addToday(beforeMidnight, now: at(24, 0, 0, 1), calendar: cal)
        XCTAssertEqual(afterMidnight.count, 2)
    }

    func testStreakNotInflatedByDoubleTap() {
        var days: [Date] = []
        days = CheckIn.addToday(days, now: at(22, 9), calendar: cal)
        days = CheckIn.addToday(days, now: at(23, 9), calendar: cal)
        days = CheckIn.addToday(days, now: at(23, 10), calendar: cal)
        XCTAssertEqual(days.count, 2)
        XCTAssertEqual(Streak.current(checkIns: days, today: at(23, 12), calendar: cal), 2)
    }
}
