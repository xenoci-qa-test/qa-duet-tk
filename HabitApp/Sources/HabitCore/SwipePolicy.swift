import Foundation

/// 목록 스와이프 규칙. 끝까지 밀어 바로 실행되는 건 체크일 때만(실수로 두 번 밀어 취소되는 걸 막음)
public enum SwipePolicy {
    public static func allowsFullSwipe(done: Bool) -> Bool { !done }

    public static func label(done: Bool) -> String { done ? "취소" : "체크" }

    /// 버튼 색: 체크는 습관 색, 취소는 회색(nil)
    public static func tint(done: Bool, color: HabitColor) -> HabitColor? { done ? nil : color }
}
