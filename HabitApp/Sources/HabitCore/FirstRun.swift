import Foundation

public enum FirstRun {
    public static func message(activeCount: Int, archivedCount: Int) -> String? {
        guard activeCount == 0 else { return nil }
        if archivedCount > 0 {
            return "모든 습관이 보관함에 있어요. 오른쪽 위 메뉴의 보관함에서 꺼낼 수 있어요."
        }
        return "첫 습관을 위에 적고 추가를 눌러 보세요. 매일 한 번 체크하면 연속 기록이 쌓여요."
    }
}
