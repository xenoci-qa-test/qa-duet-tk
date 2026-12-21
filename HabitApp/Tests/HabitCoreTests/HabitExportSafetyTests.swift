import XCTest
@testable import HabitCore

final class HabitExportSafetyTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return c
    }

    private func at(_ d: Int) -> Date {
        cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 12))!
    }

    func testNeutralizeFormulaStarts() {
        XCTAssertEqual(HabitExport.neutralize("=물 2L"), "'=물 2L")
        XCTAssertEqual(HabitExport.neutralize("+운동"), "'+운동")
        XCTAssertEqual(HabitExport.neutralize("@아침"), "'@아침")
        XCTAssertEqual(HabitExport.neutralize("\t탭"), "'\t탭")
        XCTAssertEqual(HabitExport.neutralize("물"), "물")
        XCTAssertEqual(HabitExport.neutralize("물=2L"), "물=2L")
        XCTAssertEqual(HabitExport.neutralize(""), "")
    }

    func testNeutralizeThenQuote() {
        XCTAssertEqual(HabitExport.cell("-5kg, 감량"), "\"'-5kg, 감량\"")
        XCTAssertEqual(HabitExport.cell("=\"책\""), "\"'=\"\"책\"\"\"")
    }

    func testCsvUsesSafeCell() {
        let rows = [HabitExport.Row(name: "=물 2L", checkIns: [at(21)])]
        XCTAssertEqual(HabitExport.csv(rows, calendar: cal), "habit,date\n'=물 2L,2026-12-21\n")
    }

    func testBOMOnceAtStart() {
        let rows = [HabitExport.Row(name: "물", checkIns: [at(21)])]
        let text = HabitExport.csv(rows, calendar: cal, withBOM: true)
        XCTAssertTrue(text.hasPrefix("\u{FEFF}habit,date\n"))
        XCTAssertEqual(text.filter { $0 == "\u{FEFF}" }.count, 1)
        XCTAssertFalse(HabitExport.csv(rows, calendar: cal).hasPrefix("\u{FEFF}"))
    }
}
