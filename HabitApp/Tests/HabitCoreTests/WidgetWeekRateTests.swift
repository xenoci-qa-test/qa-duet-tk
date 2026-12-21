import XCTest
@testable import HabitCore

final class WidgetWeekRateTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func day(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testOldJSONWithoutWeekRateDecodesAsZero() throws {
        let json = #"{"date":0,"done":1,"total":2}"#.data(using: .utf8)!
        let s = try JSONDecoder().decode(WidgetSnapshot.self, from: json)
        XCTAssertEqual(s.done, 1)
        XCTAssertEqual(s.total, 2)
        XCTAssertEqual(s.weekRate, 0)
    }

    func testRoundTripKeepsWeekRate() throws {
        let s = WidgetSnapshot(date: day(23), done: 1, total: 2, weekRate: 0.5)
        let back = try JSONDecoder().decode(WidgetSnapshot.self, from: JSONEncoder().encode(s))
        XCTAssertEqual(back, s)
    }

    func testWeekRateIsClamped() {
        XCTAssertEqual(WidgetSnapshot(date: day(23), done: 0, total: 1, weekRate: 3).weekRate, 1)
        XCTAssertEqual(WidgetSnapshot(date: day(23), done: 0, total: 1, weekRate: -1).weekRate, 0)
    }

    // 수요일, 일요일 시작: A 는 일·월 체크(4일 중 2일), B 는 화요일에 만들고 화요일 체크(2일 중 1일)
    func testAverageWithMidWeekHabit() {
        let s = WidgetSnapshot.make(checkIns: [[day(20), day(21)], [day(22)]],
                                    createdAts: [day(1), day(22, 9)],
                                    today: day(23), weekStart: .sunday, calendar: cal)
        XCTAssertEqual(s.weekRate, 0.5, accuracy: 0.0001)
        XCTAssertEqual(s.total, 2)
    }

    func testNoHabitsIsZeroAndHidden() {
        let s = WidgetSnapshot.make(checkIns: [], today: day(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(s.weekRate, 0)
        XCTAssertNil(WidgetSnapshot.weekLabel(s, today: day(23), calendar: cal))
    }

    func testWeekLabelSameDayShownOtherDayHidden() {
        let s = WidgetSnapshot(date: day(23), done: 1, total: 2, weekRate: 0.5)
        XCTAssertEqual(WidgetSnapshot.weekLabel(s, today: day(23, 22), calendar: cal), "이번 주 50%")
        XCTAssertNil(WidgetSnapshot.weekLabel(s, today: day(24, 0), calendar: cal))
        XCTAssertNil(WidgetSnapshot.weekLabel(nil, today: day(23), calendar: cal))
    }
}
