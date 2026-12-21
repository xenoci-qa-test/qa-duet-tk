import Foundation

public enum HabitRename {
    public static let maxLength = 30

    /// 새 이름이 비었거나 공백뿐이면 지금 이름을 그대로 돌려준다.
    /// 길면 글자(Character) 단위로 maxLength 에서 자른다.
    public static func apply(_ input: String, to current: String) -> String {
        guard let normalized = HabitName.normalize(input) else { return current }
        if normalized.count <= maxLength { return normalized }
        let cut = String(normalized.prefix(maxLength))
        return cut.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func canSave(_ input: String, current: String) -> Bool {
        apply(input, to: current) != current
    }
}
