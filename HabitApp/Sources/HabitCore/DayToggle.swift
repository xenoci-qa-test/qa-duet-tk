import Foundation

/// 달력에서 특정 날짜 체크·취소
public enum DayToggle {
    /// 오늘까지만 바꿀 수 있음
    public static func canToggle(_ day: Date, today: Date, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: day) <= calendar.startOfDay(for: today)
    }

    public static func isChecked(_ checkIns: [Date], on day: Date, calendar: Calendar = .current) -> Bool {
        checkIns.contains { calendar.isDate($0, inSameDayAs: day) }
    }

    /// 그 날 기록이 있으면 모두 지우고, 없으면 그 날 정오로 하나 넣음. 미래면 그대로
    public static func toggle(_ checkIns: [Date], day: Date, today: Date, calendar: Calendar = .current) -> [Date] {
        guard canToggle(day, today: today, calendar: calendar) else { return checkIns }
        if isChecked(checkIns, on: day, calendar: calendar) {
            return checkIns.filter { !calendar.isDate($0, inSameDayAs: day) }
        }
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: calendar.startOfDay(for: day))
            ?? calendar.startOfDay(for: day)
        return (checkIns + [noon]).sorted()
    }
}
