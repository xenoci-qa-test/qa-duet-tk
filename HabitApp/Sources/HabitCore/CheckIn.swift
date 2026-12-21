import Foundation

/// 오늘 체크 넣기. 같은 날 이미 있으면 그대로 둔다
public enum CheckIn {
    public static func isChecked(_ checkIns: [Date], on day: Date, calendar: Calendar = .current) -> Bool {
        checkIns.contains { calendar.isDate($0, inSameDayAs: day) }
    }

    public static func addToday(_ checkIns: [Date], now: Date, calendar: Calendar = .current) -> [Date] {
        isChecked(checkIns, on: now, calendar: calendar) ? checkIns : checkIns + [now]
    }
}
