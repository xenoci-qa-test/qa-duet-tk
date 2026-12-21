import XCTest
@testable import HabitCore

final class WeeklyFootnoteTests: XCTestCase {
    func testFootnoteShowsTotals() {
        XCTAssertEqual(
            WeeklyOverview.footnote(done: [3, 7, 1], goals: [3, 7, 5]),
            "목표 15회 중 11회 (습관별 목표 횟수 합계 기준)"
        )
    }

    func testFootnoteCapsOverGoal() {
        XCTAssertEqual(
            WeeklyOverview.footnote(done: [9, 0], goals: [3, 2]),
            "목표 5회 중 3회 (습관별 목표 횟수 합계 기준)"
        )
    }

    func testFootnoteEmptyIsNil() {
        XCTAssertNil(WeeklyOverview.footnote(done: [], goals: []))
    }
}
