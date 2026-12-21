import XCTest
@testable import HabitCore

final class ReminderTests: XCTestCase {
    var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }()

    func d(_ y: Int, _ m: Int, _ day: Int, _ h: Int, _ min: Int = 0, _ s: Int = 0) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day, hour: h, minute: min, second: s))!
    }

    func testClampFoldsIntoOneDay() {
        XCTAssertEqual(Reminder.clampMinutes(-1), 1439)
        XCTAssertEqual(Reminder.clampMinutes(1500), 60)
        XCTAssertEqual(Reminder.clampMinutes(0), 0)
        XCTAssertEqual(Reminder.clampMinutes(1440), 0)
    }

    func testComponents() {
        let c = Reminder.components(minutes: 21 * 60 + 30)
        XCTAssertEqual(c.hour, 21)
        XCTAssertEqual(c.minute, 30)
    }

    func testLaterTodayFiresToday() {
        let next = Reminder.nextFire(after: d(2026, 12, 21, 20), minutes: 21 * 60, calendar: cal)
        XCTAssertEqual(next, d(2026, 12, 21, 21))
    }

    func testPassedTimeFiresTomorrow() {
        let next = Reminder.nextFire(after: d(2026, 12, 21, 21, 30), minutes: 21 * 60, calendar: cal)
        XCTAssertEqual(next, d(2026, 12, 22, 21))
    }

    func testExactlyOnTheMinuteGoesToTomorrow() {
        let next = Reminder.nextFire(after: d(2026, 12, 21, 21, 0, 0), minutes: 21 * 60, calendar: cal)
        XCTAssertEqual(next, d(2026, 12, 22, 21))
    }

    func testOneSecondBeforeFiresToday() {
        let next = Reminder.nextFire(after: d(2026, 12, 21, 20, 59, 59), minutes: 21 * 60, calendar: cal)
        XCTAssertEqual(next, d(2026, 12, 21, 21))
    }

    func testYearEndRollsOver() {
        let next = Reminder.nextFire(after: d(2026, 12, 31, 23, 50), minutes: 9 * 60, calendar: cal)
        XCTAssertEqual(next, d(2027, 1, 1, 9))
    }

    func testMessage() {
        XCTAssertEqual(Reminder.message(remaining: 0), "오늘 습관을 모두 끝냈어요")
        XCTAssertEqual(Reminder.message(remaining: 2), "오늘 습관 2개가 남았어요")
        XCTAssertEqual(Reminder.message(remaining: -1), "오늘 습관을 모두 끝냈어요")
    }
}
