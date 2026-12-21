import XCTest
@testable import HabitCore

final class StatsSummaryTests: XCTestCase {
    let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }()

    func at(_ d: Int, _ h: Int) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testCountsHabitsDoneToday() {
        let n = StatsSummary.doneToday([
            [at(21, 8)],
            [at(20, 23)],
            [at(19, 9), at(21, 23)],
            []
        ], today: at(21, 12), calendar: cal)
        XCTAssertEqual(n, 2)
    }

    func testTwoCheckInsSameDayCountOnce() {
        let n = StatsSummary.doneToday([[at(21, 7), at(21, 20)]], today: at(21, 12), calendar: cal)
        XCTAssertEqual(n, 1)
    }

    func testLines() {
        XCTAssertEqual(StatsSummary.line(total: 0, done: 0), "습관 없음")
        XCTAssertEqual(StatsSummary.line(total: 3, done: 2), "오늘 2/3 완료")
        XCTAssertEqual(StatsSummary.line(total: 2, done: 5), "오늘 2/2 완료")
    }
}
