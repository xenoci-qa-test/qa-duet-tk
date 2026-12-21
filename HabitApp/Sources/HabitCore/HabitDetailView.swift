import SwiftUI

public struct HabitDetailView: View {
    let habit: Habit
    private let calendar = Calendar.current
    @State private var showRename = false
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue

    public init(habit: Habit) { self.habit = habit }

    private var checkedDays: Set<Date> {
        Set(habit.checkIns.map { calendar.startOfDay(for: $0) })
    }

    private var weekStart: WeekStart { WeekStart.resolve(stored: weekStartRaw) }

    public var body: some View {
        let days = WeekRate.recentDays(today: .now, calendar: calendar)
        let rate = WeekStart.rate(checkIns: habit.checkIns, createdAt: habit.createdAt, today: .now,
                                  weekStart: weekStart, calendar: calendar)
        VStack(spacing: 24) {
            HStack(spacing: 8) {
                ForEach(days, id: \.self) { day in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(checkedDays.contains(day) ? Color.green : Color.gray.opacity(0.2))
                            .frame(width: 32, height: 32)
                        Text(day, format: .dateTime.weekday(.narrow))
                            .font(.caption2)
                    }
                }
            }
            Text("이번 주(\(weekStart.label)부터) 달성률 \(Int((rate * 100).rounded()))%")
                .font(.headline)
            Text("연속 \(Streak.current(checkIns: habit.checkIns, today: .now, calendar: calendar))일")
                .foregroundStyle(.secondary)
            Button(checkedDays.contains(calendar.startOfDay(for: .now)) ? "오늘 완료" : "오늘 체크") {
                if !checkedDays.contains(calendar.startOfDay(for: .now)) {
                    habit.checkIns.append(.now)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .navigationTitle(habit.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("이름 바꾸기") { showRename = true }
            }
        }
        .sheet(isPresented: $showRename) {
            HabitRenameView(habit: habit)
        }
    }
}
