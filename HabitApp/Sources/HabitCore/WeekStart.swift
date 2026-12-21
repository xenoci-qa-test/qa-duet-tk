import Foundation

public enum WeekStart: Int, CaseIterable {
    case sunday = 1
    case monday = 2

    public static let key = "weekStart"

    public var label: String {
        switch self {
        case .sunday: return "일요일"
        case .monday: return "월요일"
        }
    }

    /// 사용자가 고른 적 없으면 기기 지역 설정의 첫 요일을 따른다.
    public static func defaultValue(calendar: Calendar = .current) -> WeekStart {
        calendar.firstWeekday == 2 ? .monday : .sunday
    }

    /// 저장값이 없거나 이상하면 기본값.
    public static func resolve(stored: Int?, calendar: Calendar = .current) -> WeekStart {
        stored.flatMap(WeekStart.init(rawValue:)) ?? defaultValue(calendar: calendar)
    }

    /// 이번 주 시작 요일부터 오늘까지의 날들(오래된 날이 먼저).
    public static func daysSoFar(today: Date, weekStart: WeekStart, calendar: Calendar = .current) -> [Date] {
        var cal = calendar
        cal.firstWeekday = weekStart.rawValue
        let todayStart = cal.startOfDay(for: today)
        guard let weekBegin = cal.dateInterval(of: .weekOfYear, for: todayStart)?.start else { return [todayStart] }
        var days: [Date] = []
        var day = cal.startOfDay(for: weekBegin)
        while day <= todayStart {
            days.append(day)
            guard let next = cal.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return days.isEmpty ? [todayStart] : days
    }

    /// 이번 주(시작 요일부터 오늘까지) 달성률.
    public static func rate(checkIns: [Date], today: Date, weekStart: WeekStart, calendar: Calendar = .current) -> Double {
        let days = daysSoFar(today: today, weekStart: weekStart, calendar: calendar)
        let checked = Set(checkIns.map { calendar.startOfDay(for: $0) })
        let hits = days.filter { checked.contains($0) }.count
        return Double(hits) / Double(days.count)
    }
}
