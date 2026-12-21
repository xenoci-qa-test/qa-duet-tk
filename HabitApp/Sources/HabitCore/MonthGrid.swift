import Foundation

/// 월간 달력 칸 계산
public enum MonthGrid {
    /// 그 달 1일 0시
    public static func startOfMonth(_ date: Date, calendar: Calendar) -> Date {
        let c = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: c) ?? calendar.startOfDay(for: date)
    }

    public static func shift(_ month: Date, by months: Int, calendar: Calendar) -> Date {
        let start = startOfMonth(month, calendar: calendar)
        return calendar.date(byAdding: .month, value: months, to: start) ?? start
    }

    public static func daysInMonth(_ month: Date, calendar: Calendar) -> Int {
        calendar.range(of: .day, in: .month, for: startOfMonth(month, calendar: calendar))?.count ?? 30
    }

    /// 1일 앞 빈칸 수(달력의 firstWeekday 기준)
    public static func leadingBlanks(_ month: Date, calendar: Calendar) -> Int {
        let wd = calendar.component(.weekday, from: startOfMonth(month, calendar: calendar))
        return (wd - calendar.firstWeekday + 7) % 7
    }

    /// 앞 빈칸은 nil, 그 뒤로 날짜
    public static func cells(_ month: Date, calendar: Calendar) -> [Date?] {
        let start = startOfMonth(month, calendar: calendar)
        let blanks: [Date?] = Array(repeating: nil, count: leadingBlanks(month, calendar: calendar))
        let days: [Date?] = (0..<daysInMonth(month, calendar: calendar)).map {
            calendar.date(byAdding: .day, value: $0, to: start)
        }
        return blanks + days
    }

    /// 그 달에 체크한 날 수(같은 날 여러 번은 하루)
    public static func checkedDays(_ checkIns: [Date], month: Date, calendar: Calendar) -> Int {
        let start = startOfMonth(month, calendar: calendar)
        let days = Set(checkIns.map { calendar.startOfDay(for: $0) })
        return days.filter { calendar.isDate($0, equalTo: start, toGranularity: .month) }.count
    }

    /// 요일 머리글을 firstWeekday 부터
    public static func weekdayHeaders(calendar: Calendar) -> [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let shift = calendar.firstWeekday - 1
        return Array(symbols[shift...] + symbols[..<shift])
    }

    public static func title(_ month: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month], from: month)
        return "\(c.year ?? 0)년 \(c.month ?? 0)월"
    }
}
