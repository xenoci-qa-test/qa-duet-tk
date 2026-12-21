import Foundation

/// 습관 기록을 CSV 로 내보내기
public enum HabitExport {
    public struct Row: Equatable {
        public let name: String
        public let checkIns: [Date]
        public init(name: String, checkIns: [Date]) {
            self.name = name
            self.checkIns = checkIns
        }
    }

    public static let header = "habit,date"
    public static let fileName = "habits.csv"
    /// 윈도우 엑셀이 UTF-8 로 열게 하는 표식
    public static let bom = "\u{FEFF}"

    /// 엑셀·넘버스가 수식으로 읽는 첫 글자
    static let formulaStarts: Set<Character> = ["=", "+", "-", "@", "\t", "\r"]

    /// 수식으로 실행되지 않게 앞에 작은따옴표
    public static func neutralize(_ field: String) -> String {
        guard let first = field.first, formulaStarts.contains(first) else { return field }
        return "'" + field
    }

    /// 쉼표·따옴표·줄바꿈이 있으면 따옴표로 감싸고 안의 따옴표는 두 번
    public static func escape(_ field: String) -> String {
        let needsQuote = field.contains(",") || field.contains("\"") || field.contains("\n") || field.contains("\r")
        guard needsQuote else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// 수식 막기 → 감싸기 순서
    public static func cell(_ field: String) -> String {
        escape(neutralize(field))
    }

    public static func day(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// 습관 순서는 그대로, 습관마다 날짜 오름차순, 같은 날은 한 줄
    public static func csv(_ rows: [Row], calendar: Calendar = .current, withBOM: Bool = false) -> String {
        var lines = [header]
        for row in rows {
            let days = Set(row.checkIns.map { calendar.startOfDay(for: $0) }).sorted()
            let name = cell(row.name)
            for d in days {
                lines.append("\(name),\(day(d, calendar: calendar))")
            }
        }
        let body = lines.joined(separator: "\n") + "\n"
        return withBOM ? bom + body : body
    }

    /// 헤더 뺀 기록 줄 수
    public static func recordCount(_ rows: [Row], calendar: Calendar = .current) -> Int {
        rows.reduce(0) { $0 + Set($1.checkIns.map { calendar.startOfDay(for: $0) }).count }
    }
}
