import SwiftUI
import SwiftData

public struct ArchiveView: View {
    @Query(sort: [SortDescriptor(\Habit.sortIndex), SortDescriptor(\Habit.createdAt)])
    private var habits: [Habit]
    @Environment(\.modelContext) private var context
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue

    public init() {}

    public var body: some View {
        let stored = HabitArchive.archived(habits)
        List {
            if stored.isEmpty {
                Text("보관한 습관이 없어요")
                    .foregroundStyle(.secondary)
            }
            ForEach(stored) { habit in
                HStack {
                    Circle()
                        .fill(HabitColor.resolve(habit.colorName).color)
                        .frame(width: 10, height: 10)
                    VStack(alignment: .leading) {
                        Text(habit.name)
                        Text("기록 \(Set(habit.checkIns.map { Calendar.current.startOfDay(for: $0) }).count)일")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("꺼내기") { restore(habit) }
                        .buttonStyle(.bordered)
                }
            }
        }
        .navigationTitle("보관함")
    }

    private func restore(_ habit: Habit) {
        HabitArchive.restore(habit, among: habits)
        try? context.save()
        WidgetRefresh.run(habits: HabitArchive.active(habits), storedWeekStart: weekStartRaw)
    }
}
