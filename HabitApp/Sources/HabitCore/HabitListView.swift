import SwiftUI
import SwiftData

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
            }
            .navigationTitle("습관")
        }
    }

    private func add() {
        guard let name = HabitName.normalize(newName) else { return }
        context.insert(Habit(name: name))
        newName = ""
    }
}
