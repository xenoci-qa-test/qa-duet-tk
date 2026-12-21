import XCTest
@testable import HabitCore

final class WeekStartTests: XCTestCase {
    var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }()

    func d(_ y: Int, _ m: Int, _ day: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day, hour: h))!
    }

    func testWednesdaySundayStartIsFourDays() {
        let days = WeekStart.daysSoFar(today: d(2026, 12, 23), weekStart: .sunday, calendar: cal)
        XCTAssertEqual(days.count, 4)
        XCTAssertEqual(days.first, cal.startOfDay(for: d(2026, 12, 20)))
    }

    func testWednesdayMondayStartIsThreeDays() {
        let days = WeekStart.daysSoFar(today: d(2026, 12, 23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(days.count, 3)
        XCTAssertEqual(days.first, cal.startOfDay(for: d(2026, 12, 21)))
    }

    func testSundayWithMondayStartIsSevenDays() {
        let days = WeekStart.daysSoFar(today: d(2026, 12, 20), weekStart: .monday, calendar: cal)
        XCTAssertEqual(days.count, 7)
        XCTAssertEqual(days.first, cal.startOfDay(for: d(2026, 12, 14)))
    }

    func testFirstDayOfWeekIsOneDay() {
        XCTAssertEqual(WeekStart.daysSoFar(today: d(2026, 12, 21, 0), weekStart: .monday, calendar: cal).count, 1)
    }

    func testRateChangesWithWeekStart() {
        let ins = [d(2026, 12, 20, 9), d(2026, 12, 22, 9)]
        XCTAssertEqual(WeekStart.rate(checkIns: ins, today: d(2026, 12, 23), weekStart: .sunday, calendar: cal), 0.5, accuracy: 0.0001)
        XCTAssertEqual(WeekStart.rate(checkIns: ins, today: d(2026, 12, 23), weekStart: .monday, calendar: cal), 1.0 / 3.0, accuracy: 0.0001)
    }

    func testCreatedMidWeekNarrowsDenominator() {
        let ins = [d(2026, 12, 22, 9)]
        let rate = WeekStart.rate(checkIns: ins, createdAt: d(2026, 12, 22, 8), today: d(2026, 12, 23),
                                  weekStart: .sunday, calendar: cal)
        XCTAssertEqual(rate, 0.5, accuracy: 0.0001)
    }

    func testCreatedInFutureCountsOneDay() {
        let rate = WeekStart.rate(checkIns: [d(2026, 12, 23, 9)], createdAt: d(2026, 12, 25), today: d(2026, 12, 23),
                                  weekStart: .monday, calendar: cal)
        XCTAssertEqual(rate, 1.0, accuracy: 0.0001)
    }

    func testResolveFallsBackToRegionDefault() {
        var mondayCal = cal
        mondayCal.firstWeekday = 2
        XCTAssertEqual(WeekStart.resolve(stored: nil, calendar: mondayCal), .monday)
        XCTAssertEqual(WeekStart.resolve(stored: 7, calendar: mondayCal), .monday)
        XCTAssertEqual(WeekStart.resolve(stored: 1, calendar: mondayCal), .sunday)
        var sundayCal = cal
        sundayCal.firstWeekday = 1
        XCTAssertEqual(WeekStart.resolve(stored: nil, calendar: sundayCal), .sunday)
    }

    func testSaturdayRegionFallsBackToSunday() {
        var saturdayCal = cal
        saturdayCal.firstWeekday = 7
        XCTAssertEqual(WeekStart.defaultValue(calendar: saturdayCal), .sunday)
        XCTAssertFalse(WeekStart.regionMatches(calendar: saturdayCal))
        XCTAssertTrue(WeekStart.regionMatches(calendar: cal))
    }
}
