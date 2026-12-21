import Foundation
import SwiftData

@Model
public final class Habit {
    public var name: String
    public var checkIns: [Date]
    public var createdAt: Date
    public var sortIndex: Int = 0
    /// 예전 버전에서 만든 습관은 이 칸이 없으니 기본값 초록으로 열림
    public var colorName: String = "green"
    /// 주 목표 횟수(1~7). 예전 습관은 매일(7)
    public var weeklyGoal: Int = 7
    /// 보관한 습관은 목록·위젯에서 빠짐. 예전 습관은 보관 안 됨
    public var isArchived: Bool = false

    public init(name: String, checkIns: [Date] = [], createdAt: Date = .now, sortIndex: Int = 0,
                colorName: String = "green", weeklyGoal: Int = 7, isArchived: Bool = false) {
        self.name = name
        self.checkIns = checkIns
        self.createdAt = createdAt
        self.sortIndex = sortIndex
        self.colorName = colorName
        self.weeklyGoal = weeklyGoal
        self.isArchived = isArchived
    }
}

public enum Streak {
    /// 오늘(또는 오늘 아직 안 했으면 어제)부터 거꾸로 이어진 날 수
    public static func current(checkIns: [Date], today: Date, calendar: Calendar = .current) -> Int {
        let days = Set(checkIns.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) {
            guard let y = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = y
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }
}

public enum WeekRate {
    /// 오늘부터 거꾸로 count 일, 오래된 날이 먼저
    public static func recentDays(today: Date, count: Int = 7, calendar: Calendar = .current) -> [Date] {
        let start = calendar.startOfDay(for: today)
        return (0..<count).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: start) }
    }

    /// 분모 = 만든 날부터 오늘까지 일수(최대 7, 최소 1)
    public static func rate(checkIns: [Date], createdAt: Date, today: Date, calendar: Calendar = .current) -> Double {
        let start = calendar.startOfDay(for: today)
        let created = calendar.startOfDay(for: createdAt)
        let age = (calendar.dateComponents([.day], from: created, to: start).day ?? 0) + 1
        let window = max(1, min(7, age))
        let days = Set(checkIns.map { calendar.startOfDay(for: $0) })
        let hits = recentDays(today: today, count: window, calendar: calendar).filter { days.contains($0) }.count
        return Double(hits) / Double(window)
    }
}

public enum TodaySummary {
    /// 오늘 한 번이라도 체크한 습관 수
    public static func checkedCount(_ habitsCheckIns: [[Date]], today: Date, calendar: Calendar = .current) -> Int {
        habitsCheckIns.filter { ins in ins.contains { calendar.isDate($0, inSameDayAs: today) } }.count
    }

    /// 위젯에 보일 글자
    public static func label(done: Int, total: Int) -> String {
        total == 0 ? "습관 없음" : "\(min(done, total))/\(total)"
    }
}

public enum HabitName {
    /// 제로폭 공백 제거, 앞뒤 공백 제거, NFC 정규화. 빈 이름이면 nil
    public static func normalize(_ raw: String) -> String? {
        let cleaned = raw
            .replacingOccurrences(of: "\u{200B}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .precomposedStringWithCanonicalMapping
        return cleaned.isEmpty ? nil : cleaned
    }
}
