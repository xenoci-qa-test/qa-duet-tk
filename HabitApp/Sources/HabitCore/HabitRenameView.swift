import SwiftUI
import SwiftData

public struct HabitRenameView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    public init(habit: Habit) {
        self.habit = habit
        _text = State(initialValue: habit.name)
    }

    public var body: some View {
        NavigationStack {
            Form {
                TextField("습관 이름", text: $text)
                Text("\(min(text.count, HabitRename.maxLength))/\(HabitRename.maxLength)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("이름 바꾸기")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        habit.name = HabitRename.apply(text, to: habit.name)
                        try? context.save()
                        dismiss()
                    }
                    .disabled(!HabitRename.canSave(text, current: habit.name))
                }
            }
        }
    }
}
