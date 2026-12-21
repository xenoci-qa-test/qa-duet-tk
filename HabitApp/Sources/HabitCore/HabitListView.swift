import SwiftUI
import SwiftData

public struct HabitListView: View {
    @Query(sort: [SortDescriptor(\Habit.sortIndex), SortDescriptor(\Habit.createdAt)])
    private var habits: [Habit]
    @Environment(\.modelContext) private var context
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue
    @State private var newName = ""

    public init() {}

    private var weekStart: WeekStart { WeekStart.resolve(stored: weekStartRaw) }
    private var visible: [Habit] { HabitArchive.active(habits) }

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
                if let tip = FirstRun.message(activeCount: visible.count, archivedCount: habits.count - visible.count) {
                    Section {
                        Text(tip)
                            .foregroundStyle(.secondary)
                    }
                }
                ForEach(visible) { habit in
                    let done = CheckIn.isChecked(habit.checkIns, on: .now)
                    let hc = HabitColor.resolve(habit.colorName)
                    let goal = WeeklyGoal.clamp(habit.weeklyGoal)
                    let doneWeek = WeeklyGoal.doneThisWeek(checkIns: habit.checkIns, today: .now, weekStart: weekStart)
                    NavigationLink {
                        HabitDetailView(habit: habit)
                    } label: {
                        HStack {
                            Circle()
                                .fill(hc.color)
                                .frame(width: 10, height: 10)
                            Text(habit.name)
                            if done {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(hc.color)
                            }
                            Spacer()
                            if goal < WeeklyGoal.range.upperBound {
                                HStack(spacing: 2) {
                                    if GoalBadge.shows(done: doneWeek, goal: goal) {
                                        Image(systemName: GoalBadge.symbol)
                                            .foregroundStyle(.yellow)
                                    }
                                    Text("\(doneWeek)/\(goal)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(GoalBadge.accessibilityLabel(done: doneWeek, goal: goal))
                            } else {
                                Text("\(Streak.current(checkIns: habit.checkIns, today: .now))일")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: SwipePolicy.allowsFullSwipe(done: done)) {
                        Button(SwipePolicy.label(done: done)) {
                            toggle(habit)
                        }
                        .tint(SwipePolicy.tint(done: done, color: hc)?.color ?? .gray)
                    }
                }
                .onDelete(perform: delete)
                .onMove(perform: move)
            }
            .navigationTitle("습관")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink("설정") { SettingsView() }
                }
                ToolbarItem(placement: .secondaryAction) {
                    NavigationLink("내보내기") { ExportView() }
                }
                ToolbarItem(placement: .secondaryAction) {
                    NavigationLink("보관함") { ArchiveView() }
                }
                ToolbarItem(placement: .secondaryAction) {
                    NavigationLink("통계") { StatsView() }
                }
                #if os(iOS)
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                #endif
            }
            .onAppear {
                renumberIfNeeded()
                refreshWidget(visible)
            }
        }
    }

    private func toggle(_ habit: Habit) {
        habit.checkIns = CheckIn.toggleToday(habit.checkIns, now: .now)
        try? context.save()
        refreshWidget(visible)
    }

    private func renumberIfNeeded() {
        let list = visible
        guard HabitOrder.needsRenumber(list.map(\.sortIndex)) else { return }
        for (i, habit) in list.enumerated() where habit.sortIndex != i {
            habit.sortIndex = i
        }
        try? context.save()
    }

    private func add() {
        guard let name = HabitName.normalize(newName) else { return }
        let list = visible
        let index = HabitOrder.nextIndex(existing: list.map(\.sortIndex))
        let habit = Habit(name: name, sortIndex: index)
        context.insert(habit)
        try? context.save()
        newName = ""
        refreshWidget(list + [habit])
    }

    private func move(_ source: IndexSet, _ destination: Int) {
        let reordered = HabitOrder.moved(visible, from: source, to: destination)
        for (i, habit) in reordered.enumerated() where habit.sortIndex != i {
            habit.sortIndex = i
        }
        try? context.save()
    }

    private func delete(_ offsets: IndexSet) {
        let current = visible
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
        WidgetRefresh.run(habits: list, storedWeekStart: weekStartRaw)
    }
}
