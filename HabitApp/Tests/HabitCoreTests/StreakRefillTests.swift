import XCTest
@testable import HabitCore

/// 달력에서 빠진 날을 채우거나 지우면 연속·주 목표가 같이 바뀌는지
final class StreakRefillTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    // 오늘 23일(수). 20·21·23 했고 22 빠짐
    private var gapped: [Date] { [at(20), at(21), at(23)] }

    func testFillingGapRestoresStreak() {
        XCTAssertEqual(Streak.current(checkIns: gapped, today: at(23), calendar: cal), 1)
        let filled = DayToggle.toggle(gapped, day: at(22), today: at(23), calendar: cal)
        XCTAssertEqual(Streak.current(checkIns: filled, today: at(23), calendar: cal), 4)
    }

    func testRemovingAgainBreaksStreak() {
        let filled = DayToggle.toggle(gapped, day: at(22), today: at(23), calendar: cal)
        let removed = DayToggle.toggle(filled, day: at(22), today: at(23), calendar: cal)
        XCTAssertEqual(removed, gapped)
        XCTAssertEqual(Streak.current(checkIns: removed, today: at(23), calendar: cal), 1)
    }

    // 월요일 시작이면 이번 주 = 21~23일
    func testWeeklyGoalAndBadgeFollow() {
        let before = WeeklyGoal.doneThisWeek(checkIns: gapped, today: at(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(before, 2)
        XCTAssertFalse(GoalBadge.shows(done: before, goal: 3))

        let filled = DayToggle.toggle(gapped, day: at(22), today: at(23), calendar: cal)
        let after = WeeklyGoal.doneThisWeek(checkIns: filled, today: at(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(after, 3)
        XCTAssertTrue(GoalBadge.shows(done: after, goal: 3))
    }

    // 어제를 채우면 오늘 아직 안 했어도 연속이 이어짐
    func testFillYesterdayBeforeTodayCheck() {
        let ins = [at(20), at(21)]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at(23), calendar: cal), 0)
        let filled = DayToggle.toggle(ins, day: at(22), today: at(23), calendar: cal)
        XCTAssertEqual(Streak.current(checkIns: filled, today: at(23), calendar: cal), 3)
    }
}
