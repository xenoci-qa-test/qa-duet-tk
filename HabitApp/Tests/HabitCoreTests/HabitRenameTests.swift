import XCTest
@testable import HabitCore

final class HabitRenameTests: XCTestCase {
    func testBlankKeepsCurrent() {
        XCTAssertEqual(HabitRename.apply("", to: "물 마시기"), "물 마시기")
        XCTAssertEqual(HabitRename.apply("   ", to: "물 마시기"), "물 마시기")
        XCTAssertFalse(HabitRename.canSave("   ", current: "물 마시기"))
    }

    func testTrimsSpaces() {
        XCTAssertEqual(HabitRename.apply("  산책  ", to: "물 마시기"), "산책")
    }

    func testZeroWidthOnlyKeepsCurrent() {
        XCTAssertEqual(HabitRename.apply("\u{200B}\u{200B}", to: "독서"), "독서")
    }

    func testEmojiKept() {
        XCTAssertEqual(HabitRename.apply("🏃‍♂️ 달리기", to: "x"), "🏃‍♂️ 달리기")
    }

    func testLongNameCutByCharacter() {
        let long = String(repeating: "👍🏽", count: 40)
        let result = HabitRename.apply(long, to: "x")
        XCTAssertEqual(result.count, HabitRename.maxLength)
        XCTAssertEqual(result, String(repeating: "👍🏽", count: HabitRename.maxLength))
    }

    func testSameNameCannotSave() {
        XCTAssertFalse(HabitRename.canSave(" 독서 ", current: "독서"))
        XCTAssertTrue(HabitRename.canSave("독서 30분", current: "독서"))
    }
}
