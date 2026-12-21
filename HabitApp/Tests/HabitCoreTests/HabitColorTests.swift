import XCTest
@testable import HabitCore

final class HabitColorTests: XCTestCase {
    func testUnknownOrMissingFallsBackToGreen() {
        XCTAssertEqual(HabitColor.resolve(nil), .green)
        XCTAssertEqual(HabitColor.resolve(""), .green)
        XCTAssertEqual(HabitColor.resolve("rainbow"), .green)
        XCTAssertEqual(HabitColor.resolve("Blue"), .green)
    }

    func testEveryColorRoundTrips() {
        for c in HabitColor.allCases {
            XCTAssertEqual(HabitColor.resolve(c.rawValue), c)
        }
    }

    func testLabelsAreUniqueAndKorean() {
        let labels = HabitColor.allCases.map(\.label)
        XCTAssertEqual(Set(labels).count, labels.count)
        XCTAssertFalse(labels.contains { $0.isEmpty })
    }

    func testNewHabitDefaultsToGreen() {
        let h = Habit(name: "물 마시기")
        XCTAssertEqual(h.colorName, "green")
        XCTAssertEqual(HabitColor.resolve(h.colorName), .green)
    }

    func testHabitKeepsChosenColor() {
        let h = Habit(name: "독서", colorName: HabitColor.purple.rawValue)
        XCTAssertEqual(HabitColor.resolve(h.colorName), .purple)
    }
}
