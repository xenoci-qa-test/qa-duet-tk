import Foundation

/// 오늘 체크 넣기·빼기. 같은 날 이미 있으면 넣지 않고, 뺄 땐 그날 것만 뺀다
public enum CheckIn {
    public static func isChecked(_ checkIns: [Date], on day: Date, calendar: Calendar = .current) -> Bool {
        checkIns.contains { calendar.isDate($0, inSameDayAs: day) }
    }

    public static func addToday(_ checkIns: [Date], now: Date, calendar: Calendar = .current) -> [Date] {
        isChecked(checkIns, on: now, calendar: calendar) ? checkIns : checkIns + [now]
    }

    /// 실수로 누른 오늘 체크 되돌리기. 예전 버전이 같은 날 여러 개 넣어 뒀어도 오늘 것은 모두 뺀다
    public static func removeToday(_ checkIns: [Date], now: Date, calendar: Calendar = .current) -> [Date] {
        checkIns.filter { !calendar.isDate($0, inSameDayAs: now) }
    }

    /// 목록 스와이프용: 오늘 했으면 취소, 안 했으면 체크
    public static func toggleToday(_ checkIns: [Date], now: Date, calendar: Calendar = .current) -> [Date] {
        isChecked(checkIns, on: now, calendar: calendar)
            ? removeToday(checkIns, now: now, calendar: calendar)
            : addToday(checkIns, now: now, calendar: calendar)
    }
}
