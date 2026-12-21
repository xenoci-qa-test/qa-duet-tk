import Foundation

public enum HabitOrder {
    /// 목록에서 끌어 옮긴 결과 순서를 돌려준다. 범위를 벗어난 위치는 무시한다.
    public static func moved<T>(_ items: [T], from source: IndexSet, to destination: Int) -> [T] {
        let valid = source.filter { $0 >= 0 && $0 < items.count }
        guard !valid.isEmpty else { return items }
        let dest = max(0, min(destination, items.count))
        let picked = valid.sorted().map { items[$0] }
        var rest: [T] = []
        for (i, item) in items.enumerated() where !valid.contains(i) {
            rest.append(item)
        }
        let before = valid.filter { $0 < dest }.count
        let insertAt = max(0, min(dest - before, rest.count))
        rest.insert(contentsOf: picked, at: insertAt)
        return rest
    }

    /// 저장할 순번(0부터 차례로).
    public static func sortIndices(count: Int) -> [Int] {
        Array(0..<max(0, count))
    }

    /// 새 습관이 받을 순번: 지금 가장 큰 순번 + 1, 없으면 0.
    public static func nextIndex(existing: [Int]) -> Int {
        (existing.max() ?? -1) + 1
    }

    /// 화면 순서대로 읽은 순번이 0,1,2… 가 아니면(동점, 빈칸, 음수) 다시 매겨야 한다.
    public static func needsRenumber(_ indicesInDisplayOrder: [Int]) -> Bool {
        indicesInDisplayOrder != sortIndices(count: indicesInDisplayOrder.count)
    }
}
