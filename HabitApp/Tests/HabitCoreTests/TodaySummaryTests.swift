import XCTest
@testable import HabitCore

final class TodaySummaryTests: XCTestCase {
    func cal(_ tz: String) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: tz)!
        return c
    }

    func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

    func testCountsHabitsCheckedToday() {
        let now = at("2026-12-21T12:00:00Z")
        let habits = [
            [at("2026-12-21T01:00:00Z")],
            [at("2026-12-20T23:00:00Z")],
            [at("2026-12-19T09:00:00Z"), at("2026-12-21T11:00:00Z"), at("2026-12-21T11:30:00Z")]
        ]
        XCTAssertEqual(TodaySummary.checkedCount(habits, today: now, calendar: cal("UTC")), 2)
    }

    func testSeoulDayBoundary() {
        // 서울 12-21 00:30 체크, 서울 기준 오늘은 12-21
        let ins = [[at("2026-12-20T15:30:00Z")]]
        XCTAssertEqual(TodaySummary.checkedCount(ins, today: at("2026-12-21T03:00:00Z"), calendar: cal("Asia/Seoul")), 1)
        XCTAssertEqual(TodaySummary.checkedCount(ins, today: at("2026-12-21T03:00:00Z"), calendar: cal("UTC")), 0)
    }

    func testLabel() {
        XCTAssertEqual(TodaySummary.label(done: 0, total: 0), "습관 없음")
        XCTAssertEqual(TodaySummary.label(done: 2, total: 3), "2/3")
        XCTAssertEqual(TodaySummary.label(done: 5, total: 3), "3/3")
    }
}
