import SwiftUI
import SwiftData
import WidgetKit

public struct HabitListView: View {
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @Environment(\.modelContext) private var context
    @State private var newName = ""

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("새 습관", text: $newName)
                        Button("추가") { add() }
                            .disabled(HabitName.normalize(newName) == nil)
                    }
                }
                ForEach(habits) { habit in
                    NavigationLink {
                        HabitDetailView(habit: habit)
                    } label: {
                        HStack {
                            Text(habit.name)
                            Spacer()
                            Text("\(Streak.current(checkIns: habit.checkIns, today: .now))일")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("습관")
            .onAppear { refreshWidget(habits) }
        }
    }

    private func add() {
        guard let name = HabitName.normalize(newName) else { return }
        context.insert(Habit(name: name))
        newName = ""
        refreshWidget(habits + [])
    }

    private func delete(_ offsets: IndexSet) {
        let current = habits
        let indices = WidgetSnapshot.safeDeleteIndices(offsets, count: current.count)
        var remaining = current
        for i in indices {
            context.delete(current[i])
            remaining.remove(at: i)
        }
        try? context.save()
        refreshWidget(remaining)
    }

    private func refreshWidget(_ list: [Habit]) {
        WidgetSnapshot.store(checkIns: list.map(\.checkIns), today: .now,
                             to: UserDefaults(suiteName: WidgetSnapshot.appGroup))
        WidgetCenter.shared.reloadAllTimelines()
    }
}
