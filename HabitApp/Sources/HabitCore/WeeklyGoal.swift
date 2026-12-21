import Foundation

/// 습관별 "주 N회" 목표
public enum WeeklyGoal {
    public static let range = 1...7

    public static func clamp(_ goal: Int) -> Int {
        min(max(goal, range.lowerBound), range.upperBound)
    }

    /// 이번 주(시작 요일부터 오늘까지) 체크한 날 수. 같은 날 여러 번은 하루
    public static func doneThisWeek(checkIns: [Date], today: Date, weekStart: WeekStart,
                                    calendar: Calendar = .current) -> Int {
        let days = Set(WeekStart.daysSoFar(today: today, weekStart: weekStart, calendar: calendar))
        let checked = Set(checkIns.map { calendar.startOfDay(for: $0) })
        return days.intersection(checked).count
    }

    /// 목표 대비 비율, 넘으면 1 에서 멈춤
    public static func progress(done: Int, goal: Int) -> Double {
        min(1, Double(max(done, 0)) / Double(clamp(goal)))
    }

    /// "이번 주 3/5회" (목표를 넘어도 실제 횟수 그대로 보여 줌)
    public static func label(done: Int, goal: Int) -> String {
        "이번 주 \(max(done, 0))/\(clamp(goal))회"
    }

    public static func isMet(done: Int, goal: Int) -> Bool {
        done >= clamp(goal)
    }
}
