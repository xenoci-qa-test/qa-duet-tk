import Foundation

/// 습관 보관·복원
public enum HabitArchive {
    public static func active(_ habits: [Habit]) -> [Habit] {
        habits.filter { !$0.isArchived }
    }

    public static func archived(_ habits: [Habit]) -> [Habit] {
        habits.filter { $0.isArchived }
    }

    /// 보관. 체크 기록은 그대로
    public static func archive(_ habit: Habit) {
        habit.isArchived = true
    }

    /// 복원하면 보관 안 된 습관들 맨 뒤로
    public static func restore(_ habit: Habit, among habits: [Habit]) {
        let existing = active(habits).filter { $0 !== habit }.map(\.sortIndex)
        habit.sortIndex = HabitOrder.nextIndex(existing: existing)
        habit.isArchived = false
    }
}
