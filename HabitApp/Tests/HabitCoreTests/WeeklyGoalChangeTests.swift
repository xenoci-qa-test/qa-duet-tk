import XCTest
@testable import HabitCore

/// 주중에 목표를 바꾼 경우
final class WeeklyGoalChangeTests: XCTestCase {
    func testLoweredGoalAlreadyExceeded() {
        // 목표 5 → 3 으로 줄였는데 이미 4회
        XCTAssertEqual(WeeklyGoal.progress(done: 4, goal: 3), 1)
        XCTAssertEqual(WeeklyGoal.label(done: 4, goal: 3), "이번 주 4/3회")
        XCTAssertTrue(WeeklyGoal.isMet(done: 4, goal: 3))
        XCTAssertTrue(GoalBadge.shows(done: 4, goal: 3))
    }

    func testRaisedGoalNoLongerMet() {
        // 목표 3 → 5 로 올렸고 3회 → 별 사라지고 60%
        XCTAssertFalse(GoalBadge.shows(done: 3, goal: 5))
        XCTAssertEqual(WeeklyGoal.progress(done: 3, goal: 5), 0.6, accuracy: 0.0001)
    }

    func testRaisedToDailyHidesBadge() {
        XCTAssertFalse(GoalBadge.shows(done: 7, goal: 7))
    }
}
