import Foundation

public struct WidgetSnapshot: Codable, Equatable {
    public var date: Date
    public var done: Int
    public var total: Int

    public static let key = "widgetSnapshot"
    public static let appGroup = "group.dev.minjun.habittracker"

    public init(date: Date, done: Int, total: Int) {
        self.date = date
        self.done = done
        self.total = total
    }

    public static func make(checkIns: [[Date]], today: Date, calendar: Calendar = .current) -> WidgetSnapshot {
        WidgetSnapshot(date: today,
                       done: TodaySummary.checkedCount(checkIns, today: today, calendar: calendar),
                       total: checkIns.count)
    }

    public func save(to defaults: UserDefaults?) {
        guard let defaults, let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.key)
    }

    public static func load(from defaults: UserDefaults?) -> WidgetSnapshot? {
        guard let defaults, let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    /// 저장한 날이 오늘이 아니면 완료 수는 0
    public func displayed(today: Date, calendar: Calendar = .current) -> (done: Int, total: Int) {
        calendar.isDate(date, inSameDayAs: today) ? (done, total) : (0, total)
    }

    /// 못 읽었으면 "습관 없음"
    public static func label(_ snapshot: WidgetSnapshot?, today: Date, calendar: Calendar = .current) -> String {
        guard let snapshot else { return TodaySummary.label(done: 0, total: 0) }
        let v = snapshot.displayed(today: today, calendar: calendar)
        return TodaySummary.label(done: v.done, total: v.total)
    }
}
