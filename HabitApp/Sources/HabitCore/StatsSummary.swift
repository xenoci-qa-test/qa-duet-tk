import Foundation

public enum StatsSummary {
    public static func doneToday(_ checkInsPerHabit: [[Date]], today: Date, calendar: Calendar = .current) -> Int {
        checkInsPerHabit.filter { days in
            days.contains { calendar.isDate($0, inSameDayAs: today) }
        }.count
    }

    public static func line(total: Int, done: Int) -> String {
        if total == 0 { return "습관 없음" }
        return "오늘 \(min(done, total))/\(total) 완료"
    }
}
