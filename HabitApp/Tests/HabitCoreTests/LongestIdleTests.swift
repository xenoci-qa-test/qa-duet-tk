import XCTest
@testable import HabitCore

final class LongestIdleTests: XCTestCase {
    let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }()

    func day(_ d: Int) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 12))!
    }

    func testPicksLongestGap() {
        let r = LongestIdle.pick([
            (name: "물", checkIns: [day(20)], createdAt: day(1)),
            (name: "독서", checkIns: [day(10), day(15)], createdAt: day(1)),
            (name: "운동", checkIns: [day(21)], createdAt: day(1))
        ], today: day(21), calendar: cal)
        XCTAssertEqual(r, LongestIdle.Item(name: "독서", days: 6))
    }

    func testNeverCheckedUsesCreatedAt() {
        let r = LongestIdle.pick([
            (name: "명상", checkIns: [], createdAt: day(18))
        ], today: day(21), calendar: cal)
        XCTAssertEqual(r, LongestIdle.Item(name: "명상", days: 3))
    }

    func testAllDoneTodayIsNil() {
        let r = LongestIdle.pick([
            (name: "물", checkIns: [day(21)], createdAt: day(1)),
            (name: "새 습관", checkIns: [], createdAt: day(21))
        ], today: day(21), calendar: cal)
        XCTAssertNil(r)
    }

    func testTieKeepsFirst() {
        let r = LongestIdle.pick([
            (name: "물", checkIns: [day(19)], createdAt: day(1)),
            (name: "독서", checkIns: [day(19)], createdAt: day(1))
        ], today: day(21), calendar: cal)
        XCTAssertEqual(r?.name, "물")
    }

    func testLabels() {
        XCTAssertEqual(LongestIdle.label(nil, habitCount: 0), "습관 없음")
        XCTAssertEqual(LongestIdle.label(nil, habitCount: 2), "모든 습관을 오늘 했어요")
        XCTAssertEqual(LongestIdle.label(LongestIdle.Item(name: "독서", days: 6), habitCount: 3), "독서 · 6일째 쉬는 중")
    }
}
