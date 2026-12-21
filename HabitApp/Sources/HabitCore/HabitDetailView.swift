import SwiftUI
import SwiftData

public struct HabitDetailView: View {
    let habit: Habit
    private let calendar = Calendar.current
    @State private var showRename = false
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allHabits: [Habit]

    public init(habit: Habit) { self.habit = habit }

    private var checkedDays: Set<Date> {
        Set(habit.checkIns.map { calendar.startOfDay(for: $0) })
    }

    private var weekStart: WeekStart { WeekStart.resolve(stored: weekStartRaw) }

    private var checkedToday: Bool {
        CheckIn.isChecked(habit.checkIns, on: .now, calendar: calendar)
    }

    private var habitColor: Binding<HabitColor> {
        Binding(
            get: { HabitColor.resolve(habit.colorName) },
            set: { newValue in
                habit.colorName = newValue.rawValue
                try? context.save()
            }
        )
    }

    private var goal: Binding<Int> {
        Binding(
            get: { WeeklyGoal.clamp(habit.weeklyGoal) },
            set: { newValue in
                habit.weeklyGoal = WeeklyGoal.clamp(newValue)
                try? context.save()
            }
        )
    }

    public var body: some View {
        let days = WeekRate.recentDays(today: .now, calendar: calendar)
        let rate = WeekStart.rate(checkIns: habit.checkIns, createdAt: habit.createdAt, today: .now,
                                  weekStart: weekStart, calendar: calendar)
        let doneWeek = WeeklyGoal.doneThisWeek(checkIns: habit.checkIns, today: .now, weekStart: weekStart, calendar: calendar)
        let tint = HabitColor.resolve(habit.colorName).color
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(days, id: \.self) { day in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(checkedDays.contains(day) ? tint : Color.gray.opacity(0.2))
                            .frame(width: 32, height: 32)
                        Text(day, format: .dateTime.weekday(.narrow))
                            .font(.caption2)
                    }
                }
            }
            NavigationLink("월간 보기") {
                MonthCalendarView(habit: habit)
            }
            .font(.callout)
            VStack(spacing: 6) {
                Text(WeeklyGoal.label(done: doneWeek, goal: habit.weeklyGoal))
                    .font(.headline)
                ProgressView(value: WeeklyGoal.progress(done: doneWeek, goal: habit.weeklyGoal))
                    .tint(tint)
                    .frame(maxWidth: 240)
                Text("이번 주(\(weekStart.label)부터) 달성률 \(Int((rate * 100).rounded()))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text("연속 \(Streak.current(checkIns: habit.checkIns, today: .now, calendar: calendar))일")
                .foregroundStyle(.secondary)
            if let rest = LongestIdle.restLabel(days: LongestIdle.daysSince(checkIns: habit.checkIns, createdAt: habit.createdAt, today: .now, calendar: calendar)) {
                Text(rest)
                    .font(.callout)
                    .foregroundStyle(.orange)
            }
            Button(checkedToday ? "오늘 완료" : "오늘 체크") {
                update(CheckIn.addToday(habit.checkIns, now: .now, calendar: calendar))
            }
            .buttonStyle(.borderedProminent)
            .tint(tint)
            .disabled(checkedToday)
            if checkedToday {
                Button("체크 취소", role: .destructive) {
                    update(CheckIn.removeToday(habit.checkIns, now: .now, calendar: calendar))
                }
                .buttonStyle(.bordered)
            }
            Stepper("주 \(WeeklyGoal.clamp(habit.weeklyGoal))회 목표", value: goal, in: WeeklyGoal.range)
                .frame(maxWidth: 260)
            Picker("색", selection: habitColor) {
                ForEach(HabitColor.allCases) { c in
                    Text(c.label).tag(c)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .navigationTitle(habit.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("이름 바꾸기") { showRename = true }
            }
            ToolbarItem(placement: .secondaryAction) {
                Button("보관") { archive() }
            }
        }
        .sheet(isPresented: $showRename) {
            HabitRenameView(habit: habit)
        }
    }

    private func update(_ newCheckIns: [Date]) {
        guard newCheckIns != habit.checkIns else { return }
        habit.checkIns = newCheckIns
        try? context.save()
        // 앱을 닫고 바로 위젯을 봐도 체크·취소가 반영돼 있게
        WidgetRefresh.run(habits: HabitArchive.active(allHabits), storedWeekStart: weekStartRaw)
    }

    private func archive() {
        HabitArchive.archive(habit)
        try? context.save()
        WidgetRefresh.run(habits: HabitArchive.active(allHabits), storedWeekStart: weekStartRaw)
        dismiss()
    }
}
