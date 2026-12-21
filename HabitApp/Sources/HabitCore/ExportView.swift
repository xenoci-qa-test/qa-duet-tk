import SwiftUI
import SwiftData

public struct ExportView: View {
    @Query(sort: [SortDescriptor(\Habit.sortIndex), SortDescriptor(\Habit.createdAt)])
    private var habits: [Habit]

    public init() {}

    private var rows: [HabitExport.Row] {
        habits.map { HabitExport.Row(name: $0.name, checkIns: $0.checkIns) }
    }

    public var body: some View {
        let csv = HabitExport.csv(rows)
        let count = HabitExport.recordCount(rows)
        List {
            Section {
                Text("습관 \(habits.count)개, 기록 \(count)줄")
                ShareLink(item: csv, subject: Text("습관 기록"), preview: SharePreview(HabitExport.fileName)) {
                    Label("CSV 로 내보내기", systemImage: "square.and.arrow.up")
                }
                .disabled(count == 0)
            } footer: {
                Text("습관 이름과 체크한 날짜만 담겨요. 다른 앱(엑셀, 숫자)에서 열 수 있어요.")
            }
            Section("미리 보기") {
                Text(csv.split(separator: "\n").prefix(6).joined(separator: "\n"))
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .navigationTitle("내보내기")
    }
}
