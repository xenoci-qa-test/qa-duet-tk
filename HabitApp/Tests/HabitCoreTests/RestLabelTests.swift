import XCTest
@testable import HabitCore

final class RestLabelTests: XCTestCase {
    func testTodayShowsNothing() {
        XCTAssertNil(LongestIdle.restLabel(days: 0))
    }

    func testNegativeShowsNothing() {
        XCTAssertNil(LongestIdle.restLabel(days: -2))
    }

    func testOneDay() {
        XCTAssertEqual(LongestIdle.restLabel(days: 1), "어제 마지막으로 했어요")
    }

    func testManyDays() {
        XCTAssertEqual(LongestIdle.restLabel(days: 3), "3일째 쉬는 중")
    }

    func testDaysSinceUsesLastCheckIn() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Seoul")!
        func at(_ d: Int, _ h: Int) -> Date {
            cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
        }
        let d = LongestIdle.daysSince(checkIns: [at(15, 9), at(18, 23)], createdAt: at(1, 9), today: at(21, 8), calendar: cal)
        XCTAssertEqual(LongestIdle.restLabel(days: d), "3일째 쉬는 중")
    }
}
