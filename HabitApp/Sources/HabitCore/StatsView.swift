import SwiftUI
import SwiftData

public struct StatsView: View {
    @Query private var habits: [Habit]
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue

    public init() {}

    public var body: some View {
        let active = HabitArchive.active(habits)
        let today = Date()
        let calendar = Calendar.current
        let weekStart = WeekStart.resolve(stored: weekStartRaw)
        let doneToday = StatsSummary.doneToday(active.map(\.checkIns), today: today, calendar: calendar)
        let weekDone = active.map {
            WeeklyGoal.doneThisWeek(checkIns: $0.checkIns, today: today, weekStart: weekStart)
        }
        let weekGoals = active.map(\.weeklyGoal)
        let entries: [LongestIdle.Entry] = active.map {
            (name: $0.name, checkIns: $0.checkIns, createdAt: $0.createdAt)
        }
        let idle = LongestIdle.pick(entries, today: today, calendar: calendar)

        return List {
            Section("오늘") {
                Text(StatsSummary.line(total: active.count, done: doneToday))
                LabeledContent("습관", value: "\(active.count)개")
                LabeledContent("오늘 한 습관", value: "\(doneToday)개")
            }
            Section {
                Text(WeeklyOverview.label(done: weekDone, goals: weekGoals))
            } header: {
                Text("이번 주")
            } footer: {
                if let note = WeeklyOverview.footnote(done: weekDone, goals: weekGoals) {
                    Text(note)
                }
            }
            Section("가장 오래 쉰 습관") {
                Text(LongestIdle.label(idle, habitCount: active.count))
            }
            Section {
                LabeledContent("보관한 습관", value: "\(habits.count - active.count)개")
            }
        }
        .navigationTitle("통계")
    }
}
