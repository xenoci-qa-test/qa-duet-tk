import XCTest
@testable import HabitCore

final class WidgetDotsTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h))!
    }

    func testOldJSONHasNoDotsButKeepsCount() throws {
        let json = #"{"date":0,"done":1,"total":2,"weekRate":0.5}"#.data(using: .utf8)!
        let s = try JSONDecoder().decode(WidgetSnapshot.self, from: json)
        XCTAssertEqual(s.colors, [])
        XCTAssertEqual(s.doneFlags, [])
        XCTAssertEqual(s.dots(today: Date(timeIntervalSinceReferenceDate: 0), calendar: cal), [])
        XCTAssertEqual(s.total, 2)
    }

    func testOrderOfColorsAndDoneKept() {
        let s = WidgetSnapshot.make(checkIns: [[at(23, 8)], [], [at(23, 9)]],
                                    colorNames: ["blue", "pink", "purple"],
                                    today: at(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(s.dots(today: at(23), calendar: cal), [
            WidgetDot(color: .blue, done: true),
            WidgetDot(color: .pink, done: false),
            WidgetDot(color: .purple, done: true),
        ])
    }

    func testMissingOrUnknownColorIsGreen() {
        let s = WidgetSnapshot.make(checkIns: [[], []], colorNames: ["rainbow"],
                                    today: at(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(s.dots(today: at(23), calendar: cal).map(\.color), [.green, .green])
    }

    func testOnlySixDots() {
        let s = WidgetSnapshot.make(checkIns: Array(repeating: [], count: 9),
                                    today: at(23), weekStart: .monday, calendar: cal)
        XCTAssertEqual(s.total, 9)
        XCTAssertEqual(s.dots(today: at(23), calendar: cal).count, WidgetSnapshot.maxDots)
    }

    func testNextDayAllDotsEmpty() {
        let s = WidgetSnapshot.make(checkIns: [[at(23, 8)], [at(23, 9)]], colorNames: ["blue", "orange"],
                                    today: at(23), weekStart: .monday, calendar: cal)
        let next = s.dots(today: at(24, 0), calendar: cal)
        XCTAssertEqual(next.map(\.done), [false, false])
        XCTAssertEqual(next.map(\.color), [.blue, .orange])
    }

    func testRoundTripKeepsDots() throws {
        let s = WidgetSnapshot(date: at(23), done: 1, total: 2, weekRate: 0.5,
                               colors: ["blue", "pink"], doneFlags: [true, false])
        let back = try JSONDecoder().decode(WidgetSnapshot.self, from: JSONEncoder().encode(s))
        XCTAssertEqual(back, s)
    }
}
