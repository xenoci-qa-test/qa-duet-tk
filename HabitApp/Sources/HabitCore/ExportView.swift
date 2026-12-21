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
        let shared = HabitExport.csv(rows, withBOM: true)
        let preview = HabitExport.csv(rows)
        let count = HabitExport.recordCount(rows)
        List {
            Section {
                Text("습관 \(habits.count)개, 기록 \(count)줄")
                ShareLink(item: shared, subject: Text("습관 기록"), preview: SharePreview(HabitExport.fileName)) {
                    Label("CSV 로 내보내기", systemImage: "square.and.arrow.up")
                }
                .disabled(count == 0)
            } footer: {
                Text("습관 이름과 체크한 날짜만 담겨요. 엑셀이나 넘버스에서 한글이 깨지지 않게 열려요.")
            }
            Section("미리 보기") {
                Text(preview.split(separator: "\n").prefix(6).joined(separator: "\n"))
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .navigationTitle("내보내기")
    }
}
