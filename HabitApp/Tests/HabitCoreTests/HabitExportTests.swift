import XCTest
@testable import HabitCore

final class HabitExportTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testEscape() {
        XCTAssertEqual(HabitExport.escape("물"), "물")
        XCTAssertEqual(HabitExport.escape("물, 2L"), "\"물, 2L\"")
        XCTAssertEqual(HabitExport.escape("책 \"한 장\""), "\"책 \"\"한 장\"\"\"")
        XCTAssertEqual(HabitExport.escape("줄\n바꿈"), "\"줄\n바꿈\"")
    }

    func testSortedAndDeduped() {
        let rows = [HabitExport.Row(name: "물", checkIns: [at(21), at(20, 8), at(20, 22)])]
        XCTAssertEqual(HabitExport.csv(rows, calendar: cal), "habit,date\n물,2026-12-20\n물,2026-12-21\n")
        XCTAssertEqual(HabitExport.recordCount(rows, calendar: cal), 2)
    }

    func testKeepsHabitOrderAndSkipsEmpty() {
        let rows = [
            HabitExport.Row(name: "헬스", checkIns: [at(19)]),
            HabitExport.Row(name: "명상", checkIns: []),
            HabitExport.Row(name: "물, 2L", checkIns: [at(18)])
        ]
        XCTAssertEqual(HabitExport.csv(rows, calendar: cal),
                       "habit,date\n헬스,2026-12-19\n\"물, 2L\",2026-12-18\n")
    }

    func testEmpty() {
        XCTAssertEqual(HabitExport.csv([], calendar: cal), "habit,date\n")
        XCTAssertEqual(HabitExport.recordCount([], calendar: cal), 0)
    }

    // 서울 자정 직후 기록은 그 날짜로 (UTC 로는 전날)
    func testUsesCalendarTimeZone() {
        let rows = [HabitExport.Row(name: "물", checkIns: [at(21, 0)])]
        XCTAssertEqual(HabitExport.csv(rows, calendar: cal), "habit,date\n물,2026-12-21\n")
    }
}
