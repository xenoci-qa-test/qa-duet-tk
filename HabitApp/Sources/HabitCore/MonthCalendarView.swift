import SwiftUI
import SwiftData

public struct MonthCalendarView: View {
    let habit: Habit
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue
    @State private var month: Date = .now
    @Environment(\.modelContext) private var context
    @Query private var allHabits: [Habit]

    public init(habit: Habit) { self.habit = habit }

    private var calendar: Calendar {
        var c = Calendar.current
        c.firstWeekday = WeekStart.resolve(stored: weekStartRaw).rawValue
        return c
    }

    public var body: some View {
        let cal = calendar
        let today = Date.now
        let cells = MonthGrid.cells(month, calendar: cal)
        let checked = Set(habit.checkIns.map { cal.startOfDay(for: $0) })
        let tint = HabitColor.resolve(habit.colorName).color
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        VStack(spacing: 12) {
            HStack {
                Button { month = MonthGrid.shift(month, by: -1, calendar: cal) } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityLabel("지난달")
                Spacer()
                VStack(spacing: 2) {
                    Text(MonthGrid.title(month, calendar: cal)).font(.headline)
                    Text("\(MonthGrid.checkedDays(habit.checkIns, month: month, calendar: cal))일 체크")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button { month = MonthGrid.shift(month, by: 1, calendar: cal) } label: {
                    Image(systemName: "chevron.right")
                }
                .accessibilityLabel("다음 달")
            }
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(MonthGrid.weekdayHeaders(calendar: cal).enumerated()), id: \.offset) { _, s in
                    Text(s).font(.caption2).foregroundStyle(.secondary)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let on = checked.contains(cal.startOfDay(for: day))
                        let allowed = DayToggle.canToggle(day, today: today, calendar: cal)
                        Button {
                            toggle(day, today: today, calendar: cal)
                        } label: {
                            Text("\(cal.component(.day, from: day))")
                                .font(.caption)
                                .frame(maxWidth: .infinity, minHeight: 32)
                                .background(on ? tint.opacity(0.85) : Color.gray.opacity(0.12),
                                            in: RoundedRectangle(cornerRadius: 6))
                                .foregroundStyle(on ? Color.white : Color.primary)
                                .opacity(allowed ? 1 : 0.35)
                        }
                        .buttonStyle(.plain)
                        .disabled(!allowed)
                        .accessibilityLabel("\(cal.component(.month, from: day))월 \(cal.component(.day, from: day))일")
                        .accessibilityValue(on ? "체크함" : "안 함")
                    } else {
                        Color.clear.frame(minHeight: 32)
                    }
                }
            }
            Text("지난날을 눌러 체크하거나 지울 수 있어요")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("\(habit.name) 월간")
    }

    private func toggle(_ day: Date, today: Date, calendar: Calendar) {
        let updated = DayToggle.toggle(habit.checkIns, day: day, today: today, calendar: calendar)
        guard updated != habit.checkIns else { return }
        habit.checkIns = updated
        try? context.save()
        // 보관한 습관은 위젯에 안 보이게
        WidgetRefresh.run(habits: HabitArchive.active(allHabits), storedWeekStart: weekStartRaw)
    }
}
