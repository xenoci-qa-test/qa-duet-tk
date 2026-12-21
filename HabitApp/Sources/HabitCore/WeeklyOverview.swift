import Foundation

public enum WeeklyOverview {
    public static func metCount(done: [Int], goals: [Int]) -> Int {
        zip(done, goals).filter { $0.0 >= WeeklyGoal.clamp($0.1) }.count
    }

    public static func totals(done: [Int], goals: [Int]) -> (got: Int, total: Int) {
        let pairs = Array(zip(done, goals))
        let total = pairs.reduce(0) { $0 + WeeklyGoal.clamp($1.1) }
        let got = pairs.reduce(0) { $0 + min(max($1.0, 0), WeeklyGoal.clamp($1.1)) }
        return (got, total)
    }

    public static func percent(done: [Int], goals: [Int]) -> Int {
        let t = totals(done: done, goals: goals)
        guard t.total > 0 else { return 0 }
        return t.got * 100 / t.total
    }

    public static func label(done: [Int], goals: [Int]) -> String {
        let count = min(done.count, goals.count)
        if count == 0 { return "습관 없음" }
        let met = metCount(done: done, goals: goals)
        let pct = percent(done: done, goals: goals)
        return "이번 주 목표 달성 \(met)/\(count)개 · \(pct)%"
    }

    public static func footnote(done: [Int], goals: [Int]) -> String? {
        let t = totals(done: done, goals: goals)
        guard t.total > 0 else { return nil }
        return "목표 \(t.total)회 중 \(t.got)회 (습관별 목표 횟수 합계 기준)"
    }
}
