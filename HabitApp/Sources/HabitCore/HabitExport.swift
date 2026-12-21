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

    /// 쉼표·따옴표·줄바꿈이 있으면 따옴표로 감싸고 안의 따옴표는 두 번
    public static func escape(_ field: String) -> String {
        let needsQuote = field.contains(",") || field.contains("\"") || field.contains("\n") || field.contains("\r")
        guard needsQuote else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    public static func day(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// 습관 순서는 그대로, 습관마다 날짜 오름차순, 같은 날은 한 줄
    public static func csv(_ rows: [Row], calendar: Calendar = .current) -> String {
        var lines = [header]
        for row in rows {
            let days = Set(row.checkIns.map { calendar.startOfDay(for: $0) }).sorted()
            let name = escape(row.name)
            for d in days {
                lines.append("\(name),\(day(d, calendar: calendar))")
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 헤더 뺀 기록 줄 수
    public static func recordCount(_ rows: [Row], calendar: Calendar = .current) -> Int {
        rows.reduce(0) { $0 + Set($1.checkIns.map { calendar.startOfDay(for: $0) }).count }
    }
}
