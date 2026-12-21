import Foundation

/// 목록 행 오른쪽에 붙는 "이번 주 목표 채움" 표시
public enum GoalBadge {
    /// 매일 목표(7)는 연속 기록이 이미 보여 주니 별을 숨김
    public static func shows(done: Int, goal: Int) -> Bool {
        let g = WeeklyGoal.clamp(goal)
        return g < WeeklyGoal.range.upperBound && WeeklyGoal.isMet(done: done, goal: g)
    }

    /// 손쉬운 사용 읽기 문구
    public static func accessibilityLabel(done: Int, goal: Int) -> String {
        "이번 주 목표 \(WeeklyGoal.clamp(goal))회 중 \(max(done, 0))회"
    }

    public static let symbol = "star.fill"
}
