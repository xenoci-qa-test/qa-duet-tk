import XCTest
@testable import HabitCore

final class WidgetRefreshTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        c.firstWeekday = 1
        return c
    }

    private func day(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    private func habit() -> Habit {
        Habit(name: "운동", checkIns: [day(21), day(22)], createdAt: day(1), sortIndex: 0)
    }

    // 수요일, 월·화 체크: 일요일 시작 2/4, 월요일 시작 2/3
    func testWeekStartChangesRate() {
        let h = [habit()]
        let sun = WidgetRefresh.snapshot(habits: h, today: day(23), storedWeekStart: WeekStart.sunday.rawValue, calendar: cal)
        let mon = WidgetRefresh.snapshot(habits: h, today: day(23), storedWeekStart: WeekStart.monday.rawValue, calendar: cal)
        XCTAssertEqual(sun.weekRate, 0.5, accuracy: 0.0001)
        XCTAssertEqual(mon.weekRate, 2.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(WidgetSnapshot.weekLabel(mon, today: day(23), calendar: cal), "이번 주 67%")
    }

    func testMissingOrBadStoredValueFallsBackToRegion() {
        let h = [habit()]
        let none = WidgetRefresh.snapshot(habits: h, today: day(23), storedWeekStart: nil, calendar: cal)
        let bad = WidgetRefresh.snapshot(habits: h, today: day(23), storedWeekStart: 99, calendar: cal)
        XCTAssertEqual(none.weekRate, 0.5, accuracy: 0.0001)
        XCTAssertEqual(bad.weekRate, 0.5, accuracy: 0.0001)
    }

    // 상세 화면이 쓰는 WeekStart.rate 와 위젯 숫자가 같아야 함
    func testMatchesDetailScreen() {
        let h = Habit(name: "독서", checkIns: [day(22)], createdAt: day(22, 9), sortIndex: 0)
        let detail = WeekStart.rate(checkIns: h.checkIns, createdAt: h.createdAt, today: day(23), weekStart: .monday, calendar: cal)
        let widget = WidgetRefresh.snapshot(habits: [h], today: day(23), storedWeekStart: WeekStart.monday.rawValue, calendar: cal)
        XCTAssertEqual(widget.weekRate, detail, accuracy: 0.0001)
    }

    func testRunSavesToDefaults() {
        let suite = "widget-refresh-test"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        WidgetRefresh.run(habits: [habit()], storedWeekStart: WeekStart.sunday.rawValue, today: day(23), defaults: d, calendar: cal)
        let loaded = WidgetSnapshot.load(from: d)
        XCTAssertEqual(loaded?.total, 1)
        XCTAssertEqual(loaded?.weekRate ?? -1, 0.5, accuracy: 0.0001)
        d.removePersistentDomain(forName: suite)
    }
}
