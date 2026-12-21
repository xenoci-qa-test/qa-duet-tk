import XCTest
@testable import HabitCore

final class GoalBadgeTests: XCTestCase {
    func testShowsWhenGoalMet() {
        XCTAssertTrue(GoalBadge.shows(done: 3, goal: 3))
        XCTAssertTrue(GoalBadge.shows(done: 5, goal: 3))
        XCTAssertFalse(GoalBadge.shows(done: 2, goal: 3))
    }

    func testHiddenForDailyGoal() {
        XCTAssertFalse(GoalBadge.shows(done: 7, goal: 7))
        XCTAssertFalse(GoalBadge.shows(done: 7, goal: 10)) // 10 은 7 로 접힘
    }

    func testOddGoalClamped() {
        XCTAssertTrue(GoalBadge.shows(done: 1, goal: 0)) // 0 은 1 로 접힘
        XCTAssertEqual(GoalBadge.accessibilityLabel(done: -1, goal: 0), "이번 주 목표 1회 중 0회")
    }
}
