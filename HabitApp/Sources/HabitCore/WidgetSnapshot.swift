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

    /// 만들고 저장까지. 지운 뒤·화면이 뜰 때 부름
    @discardableResult
    public static func store(checkIns: [[Date]], today: Date, to defaults: UserDefaults?, calendar: Calendar = .current) -> WidgetSnapshot {
        let s = make(checkIns: checkIns, today: today, calendar: calendar)
        s.save(to: defaults)
        return s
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

    /// 지울 위치 중 범위 안에 있는 것만, 뒤에서부터
    public static func safeDeleteIndices(_ offsets: IndexSet, count: Int) -> [Int] {
        offsets.filter { $0 >= 0 && $0 < count }.sorted(by: >)
    }
}
