import XCTest
@testable import HabitCore

final class WeeklyGoalTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testClamp() {
        XCTAssertEqual(WeeklyGoal.clamp(0), 1)
        XCTAssertEqual(WeeklyGoal.clamp(-3), 1)
        XCTAssertEqual(WeeklyGoal.clamp(10), 7)
        XCTAssertEqual(WeeklyGoal.clamp(5), 5)
    }

    func testProgressStopsAtFull() {
        XCTAssertEqual(WeeklyGoal.progress(done: 3, goal: 5), 0.6, accuracy: 0.0001)
        XCTAssertEqual(WeeklyGoal.progress(done: 6, goal: 5), 1)
        XCTAssertEqual(WeeklyGoal.progress(done: 0, goal: 0), 0)
        XCTAssertEqual(WeeklyGoal.label(done: 6, goal: 5), "이번 주 6/5회")
        XCTAssertTrue(WeeklyGoal.isMet(done: 5, goal: 5))
        XCTAssertFalse(WeeklyGoal.isMet(done: 4, goal: 5))
    }

    // 수요일 23일. 일요일 시작이면 20~23일, 월요일 시작이면 21~23일만 셈
    func testCountsFromWeekStart() {
        let ins = [at(20), at(21), at(23)]
        XCTAssertEqual(WeeklyGoal.doneThisWeek(checkIns: ins, today: at(23), weekStart: .sunday, calendar: cal), 3)
        XCTAssertEqual(WeeklyGoal.doneThisWeek(checkIns: ins, today: at(23), weekStart: .monday, calendar: cal), 2)
    }

    func testSameDayTwiceCountsOnce() {
        let ins = [at(22, 8), at(22, 21), at(23, 9)]
        XCTAssertEqual(WeeklyGoal.doneThisWeek(checkIns: ins, today: at(23), weekStart: .monday, calendar: cal), 2)
    }

    func testLastWeekNotCounted() {
        let ins = [at(14), at(15), at(16)]
        XCTAssertEqual(WeeklyGoal.doneThisWeek(checkIns: ins, today: at(23), weekStart: .monday, calendar: cal), 0)
    }

    func testOldHabitDefaultsToDaily() {
        XCTAssertEqual(Habit(name: "물").weeklyGoal, 7)
        XCTAssertEqual(Habit(name: "헬스", weeklyGoal: 3).weeklyGoal, 3)
    }
}
