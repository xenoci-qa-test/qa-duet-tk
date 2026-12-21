import Foundation

public struct WidgetSnapshot: Codable, Equatable {
    public var date: Date
    public var done: Int
    public var total: Int
    /// 이번 주 달성률 0...1. 예전 버전 저장값엔 없어서 0 으로 읽음
    public var weekRate: Double

    public static let key = "widgetSnapshot"
    public static let appGroup = "group.dev.minjun.habittracker"

    enum CodingKeys: String, CodingKey {
        case date, done, total, weekRate
    }

    public init(date: Date, done: Int, total: Int, weekRate: Double = 0) {
        self.date = date
        self.done = done
        self.total = total
        self.weekRate = Self.clamp(weekRate)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        date = try c.decode(Date.self, forKey: .date)
        done = try c.decode(Int.self, forKey: .done)
        total = try c.decode(Int.self, forKey: .total)
        weekRate = Self.clamp(try c.decodeIfPresent(Double.self, forKey: .weekRate) ?? 0)
    }

    static func clamp(_ v: Double) -> Double {
        v.isFinite ? min(max(v, 0), 1) : 0
    }

    /// 습관별 이번 주 달성률의 평균. createdAts 가 모자라면 그 습관은 처음부터 있던 걸로 봄
    public static func weekAverage(checkIns: [[Date]], createdAts: [Date]?, today: Date,
                                   weekStart: WeekStart, calendar: Calendar = .current) -> Double {
        guard !checkIns.isEmpty else { return 0 }
        var sum = 0.0
        for (i, days) in checkIns.enumerated() {
            let created: Date
            if let createdAts, i < createdAts.count { created = createdAts[i] } else { created = .distantPast }
            sum += WeekStart.rate(checkIns: days, createdAt: created, today: today, weekStart: weekStart, calendar: calendar)
        }
        return sum / Double(checkIns.count)
    }

    public static func make(checkIns: [[Date]], createdAts: [Date]? = nil, today: Date,
                            weekStart: WeekStart? = nil, calendar: Calendar = .current) -> WidgetSnapshot {
        let ws = weekStart ?? WeekStart.defaultValue(calendar: calendar)
        return WidgetSnapshot(date: today,
                              done: TodaySummary.checkedCount(checkIns, today: today, calendar: calendar),
                              total: checkIns.count,
                              weekRate: weekAverage(checkIns: checkIns, createdAts: createdAts, today: today,
                                                    weekStart: ws, calendar: calendar))
    }

    /// 만들고 저장까지. 지운 뒤·화면이 뜰 때 부름
    @discardableResult
    public static func store(checkIns: [[Date]], createdAts: [Date]? = nil, today: Date,
                             weekStart: WeekStart? = nil, to defaults: UserDefaults?,
                             calendar: Calendar = .current) -> WidgetSnapshot {
        let s = make(checkIns: checkIns, createdAts: createdAts, today: today, weekStart: weekStart, calendar: calendar)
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

    /// "이번 주 NN%". 습관이 없거나 오늘 저장한 값이 아니면 nil (줄을 숨김)
    public static func weekLabel(_ snapshot: WidgetSnapshot?, today: Date, calendar: Calendar = .current) -> String? {
        guard let snapshot, snapshot.total > 0,
              calendar.isDate(snapshot.date, inSameDayAs: today) else { return nil }
        return "이번 주 \(Int((snapshot.weekRate * 100).rounded()))%"
    }

    /// 지울 위치 중 범위 안에 있는 것만, 뒤에서부터
    public static func safeDeleteIndices(_ offsets: IndexSet, count: Int) -> [Int] {
        offsets.filter { $0 >= 0 && $0 < count }.sorted(by: >)
    }
}
