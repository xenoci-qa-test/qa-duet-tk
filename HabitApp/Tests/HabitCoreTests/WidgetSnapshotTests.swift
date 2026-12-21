import XCTest
@testable import HabitCore

final class WidgetSnapshotTests: XCTestCase {
    var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    func at(_ iso: String) -> Date { ISO8601DateFormatter().date(from: iso)! }

    func freshDefaults() -> UserDefaults {
        UserDefaults(suiteName: "habit.test.\(UUID().uuidString)")!
    }

    func testRoundTrip() {
        let d = freshDefaults()
        let s = WidgetSnapshot(date: at("2026-12-21T09:00:00Z"), done: 2, total: 3)
        s.save(to: d)
        XCTAssertEqual(WidgetSnapshot.load(from: d), s)
    }

    func testEmptyDefaultsGivesNoHabits() {
        let d = freshDefaults()
        XCTAssertNil(WidgetSnapshot.load(from: d))
        XCTAssertEqual(WidgetSnapshot.label(nil, today: at("2026-12-21T12:00:00Z"), calendar: cal), "습관 없음")
    }

    func testMissingGroupGivesNoHabits() {
        XCTAssertNil(WidgetSnapshot.load(from: nil))
    }

    func testYesterdaySnapshotShowsZeroDone() {
        let s = WidgetSnapshot(date: at("2026-12-20T20:00:00Z"), done: 2, total: 3)
        XCTAssertEqual(WidgetSnapshot.label(s, today: at("2026-12-21T08:00:00Z"), calendar: cal), "0/3")
    }

    func testTodaySnapshotShowsDone() {
        let s = WidgetSnapshot(date: at("2026-12-21T07:00:00Z"), done: 2, total: 3)
        XCTAssertEqual(WidgetSnapshot.label(s, today: at("2026-12-21T08:00:00Z"), calendar: cal), "2/3")
    }

    func testMakeFromCheckIns() {
        let now = at("2026-12-21T12:00:00Z")
        let s = WidgetSnapshot.make(checkIns: [[now], [], [at("2026-12-20T12:00:00Z")]], today: now, calendar: cal)
        XCTAssertEqual(s.done, 1)
        XCTAssertEqual(s.total, 3)
    }

    func testStoreAfterDeleteLowersTotal() {
        let d = freshDefaults()
        let now = at("2026-12-21T12:00:00Z")
        WidgetSnapshot.store(checkIns: [[now], [], []], today: now, to: d, calendar: cal)
        XCTAssertEqual(WidgetSnapshot.label(WidgetSnapshot.load(from: d), today: now, calendar: cal), "1/3")
        WidgetSnapshot.store(checkIns: [[now], []], today: now, to: d, calendar: cal)
        XCTAssertEqual(WidgetSnapshot.label(WidgetSnapshot.load(from: d), today: now, calendar: cal), "1/2")
    }

    func testDeletingLastHabitShowsNoHabits() {
        let d = freshDefaults()
        let now = at("2026-12-21T12:00:00Z")
        WidgetSnapshot.store(checkIns: [], today: now, to: d, calendar: cal)
        XCTAssertEqual(WidgetSnapshot.label(WidgetSnapshot.load(from: d), today: now, calendar: cal), "습관 없음")
    }

    func testDoubleSwipeSkipsOutOfRange() {
        XCTAssertEqual(WidgetSnapshot.safeDeleteIndices(IndexSet([0, 2, 5]), count: 3), [2, 0])
        XCTAssertEqual(WidgetSnapshot.safeDeleteIndices(IndexSet([0]), count: 0), [])
    }
}
