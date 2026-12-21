import XCTest
@testable import HabitCore

final class WeeklyOverviewTests: XCTestCase {
    func testMetAndPercent() {
        let done = [3, 7, 1]
        let goals = [3, 7, 5]
        XCTAssertEqual(WeeklyOverview.metCount(done: done, goals: goals), 2)
        XCTAssertEqual(WeeklyOverview.percent(done: done, goals: goals), 73)
        XCTAssertEqual(WeeklyOverview.label(done: done, goals: goals), "이번 주 목표 달성 2/3개 · 73%")
    }

    func testOverGoalIsCapped() {
        XCTAssertEqual(WeeklyOverview.percent(done: [9], goals: [3]), 100)
        XCTAssertEqual(WeeklyOverview.metCount(done: [9], goals: [3]), 1)
    }

    func testEmpty() {
        XCTAssertEqual(WeeklyOverview.percent(done: [], goals: []), 0)
        XCTAssertEqual(WeeklyOverview.label(done: [], goals: []), "습관 없음")
    }

    func testZeroGoalIsClamped() {
        XCTAssertEqual(WeeklyOverview.metCount(done: [0], goals: [0]), 0)
        XCTAssertEqual(WeeklyOverview.metCount(done: [1], goals: [0]), 1)
    }
}
