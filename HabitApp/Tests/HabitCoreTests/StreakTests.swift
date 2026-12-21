import XCTest
@testable import HabitCore

final class StreakTests: XCTestCase {
    func cal(_ tz: String = "UTC") -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: tz)!
        return c
    }

    func at(_ iso: String) -> Date {
        ISO8601DateFormatter().date(from: iso)!
    }

    func testThreeDaysEndingToday() {
        let ins = [at("2026-12-21T09:00:00Z"), at("2026-12-20T09:00:00Z"), at("2026-12-19T09:00:00Z")]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at("2026-12-21T12:00:00Z"), calendar: cal()), 3)
    }

    func testTodayNotYetCountsFromYesterday() {
        let ins = [at("2026-12-20T09:00:00Z"), at("2026-12-19T09:00:00Z")]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at("2026-12-21T12:00:00Z"), calendar: cal()), 2)
    }

    func testGapBreaksStreak() {
        let ins = [at("2026-12-21T09:00:00Z"), at("2026-12-19T09:00:00Z")]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at("2026-12-21T12:00:00Z"), calendar: cal()), 1)
    }

    func testMidnightBoundary() {
        let ins = [at("2026-12-20T23:59:00Z"), at("2026-12-21T00:01:00Z")]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at("2026-12-21T00:02:00Z"), calendar: cal()), 2)
    }

    func testLeapDay() {
        let ins = [at("2028-02-28T10:00:00Z"), at("2028-02-29T10:00:00Z"), at("2028-03-01T10:00:00Z")]
        XCTAssertEqual(Streak.current(checkIns: ins, today: at("2028-03-01T12:00:00Z"), calendar: cal()), 3)
    }

    func testSeoulVsNewYork() {
        let ins = [at("2026-12-19T16:00:00Z"), at("2026-12-20T14:00:00Z")]
        let now = at("2026-12-21T03:00:00Z")
        XCTAssertEqual(Streak.current(checkIns: ins, today: now, calendar: cal("Asia/Seoul")), 1)
        XCTAssertEqual(Streak.current(checkIns: ins, today: now, calendar: cal("America/New_York")), 2)
    }

    func testWeekRateFirstDay() {
        let now = at("2026-12-21T12:00:00Z")
        XCTAssertEqual(WeekRate.rate(checkIns: [now], createdAt: at("2026-12-21T08:00:00Z"), today: now, calendar: cal()), 1.0)
    }

    func testWeekRateThirdDayAllChecked() {
        let now = at("2026-12-21T12:00:00Z")
        let ins = [at("2026-12-19T09:00:00Z"), at("2026-12-20T09:00:00Z"), now]
        XCTAssertEqual(WeekRate.rate(checkIns: ins, createdAt: at("2026-12-19T08:00:00Z"), today: now, calendar: cal()), 1.0)
    }

    func testWeekRateEighthDayCapsAtSeven() {
        let now = at("2026-12-21T12:00:00Z")
        let ins = [at("2026-12-14T09:00:00Z"), at("2026-12-18T09:00:00Z"), at("2026-12-20T09:00:00Z"), now]
        let r = WeekRate.rate(checkIns: ins, createdAt: at("2026-12-14T08:00:00Z"), today: now, calendar: cal())
        XCTAssertEqual(r, 3.0 / 7.0, accuracy: 0.0001)
    }

    func testNameNormalization() {
        XCTAssertEqual(HabitName.normalize("\u{1112}\u{1161}\u{11AB}"), "한")
        XCTAssertNil(HabitName.normalize(" \u{200B} "))
        XCTAssertEqual(HabitName.normalize("  물 마시기 "), "물 마시기")
    }
}
