import XCTest
@testable import HabitCore

final class SwipePolicyTests: XCTestCase {
    func testNotDoneAllowsFullSwipeAndChecks() {
        XCTAssertTrue(SwipePolicy.allowsFullSwipe(done: false))
        XCTAssertEqual(SwipePolicy.label(done: false), "체크")
        XCTAssertEqual(SwipePolicy.tint(done: false, color: .blue), .blue)
    }

    func testDoneBlocksFullSwipeAndCancels() {
        XCTAssertFalse(SwipePolicy.allowsFullSwipe(done: true))
        XCTAssertEqual(SwipePolicy.label(done: true), "취소")
        XCTAssertNil(SwipePolicy.tint(done: true, color: .blue))
    }

    // 끝까지 밀기를 두 번 해도 두 번째는 막혀서 체크가 남음
    func testDoubleFullSwipeKeepsCheck() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Seoul")!
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 9))!
        var days: [Date] = []
        for _ in 0..<2 {
            let done = CheckIn.isChecked(days, on: now, calendar: cal)
            if SwipePolicy.allowsFullSwipe(done: done) {
                days = CheckIn.toggleToday(days, now: now, calendar: cal)
            }
        }
        XCTAssertTrue(CheckIn.isChecked(days, on: now, calendar: cal))
        XCTAssertEqual(days.count, 1)
    }
}
