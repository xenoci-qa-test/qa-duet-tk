import Foundation

public enum LongestIdle {
    public struct Item: Equatable {
        public let name: String
        public let days: Int
        public init(name: String, days: Int) {
            self.name = name
            self.days = days
        }
    }

    public typealias Entry = (name: String, checkIns: [Date], createdAt: Date)

    public static func daysSince(checkIns: [Date], createdAt: Date, today: Date, calendar: Calendar = .current) -> Int {
        let last = checkIns.max() ?? createdAt
        let from = calendar.startOfDay(for: last)
        let to = calendar.startOfDay(for: today)
        let d = calendar.dateComponents([.day], from: from, to: to).day ?? 0
        return max(0, d)
    }

    public static func pick(_ entries: [Entry], today: Date, calendar: Calendar = .current) -> Item? {
        var best: Item?
        for e in entries {
            let d = daysSince(checkIns: e.checkIns, createdAt: e.createdAt, today: today, calendar: calendar)
            guard d > 0 else { continue }
            if let b = best, b.days >= d { continue }
            best = Item(name: e.name, days: d)
        }
        return best
    }

    public static func label(_ item: Item?, habitCount: Int) -> String {
        if habitCount == 0 { return "습관 없음" }
        guard let item else { return "모든 습관을 오늘 했어요" }
        return "\(item.name) · \(item.days)일째 쉬는 중"
    }

    public static func restLabel(days: Int) -> String? {
        if days <= 0 { return nil }
        if days == 1 { return "어제 마지막으로 했어요" }
        return "\(days)일째 쉬는 중"
    }
}
